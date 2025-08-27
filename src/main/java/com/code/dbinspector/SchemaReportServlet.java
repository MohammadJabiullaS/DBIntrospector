package com.code.dbinspector;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet(name = "SchemaReportServlet", urlPatterns = {"/report"})
public class SchemaReportServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String vendorStr = req.getParameter("vendor");
        String host = req.getParameter("host");
        String port = req.getParameter("port");
        String database = req.getParameter("database");
        String schema = opt(req.getParameter("schema"));
        String user = req.getParameter("user");
        String password = req.getParameter("password");
        String encrypt = opt(req.getParameter("encrypt"));
        boolean includeIndexes = req.getParameter("includeIndexes") != null;
        boolean includeSampleCounts = req.getParameter("includeSampleCounts") != null;

        Map<String, Object> model = new HashMap<>();
        model.put("error", null);

        try (Connection conn = DbUtil.connect(DbUtil.parseVendor(vendorStr), host, port, database, user, password, schema, encrypt)) {
            DatabaseMetaData meta = conn.getMetaData();

            String catalog = conn.getCatalog();
            String schemaFilter = (schema == null || schema.isBlank()) ? null : schema;

            model.put("dbProduct", meta.getDatabaseProductName());
            model.put("dbVersion", meta.getDatabaseProductVersion());
            model.put("driver", meta.getDriverName() + " " + meta.getDriverVersion());
            model.put("url", meta.getURL());
            model.put("username", meta.getUserName());
            model.put("schema", schemaFilter);

            // Tables & Views
            Map<String, Object> report = new LinkedHashMap<>();
            List<Map<String, Object>> tables = new ArrayList<>();
            List<Map<String, Object>> views = new ArrayList<>();

            try (ResultSet rs = meta.getTables(catalog, schemaFilter, "%", new String[]{"TABLE", "VIEW"})) {
                while (rs.next()) {
                    String type = rs.getString("TABLE_TYPE");
                    String tableSchema = rs.getString("TABLE_SCHEM");
                    String tableName = rs.getString("TABLE_NAME");
                    String remarks = rs.getString("REMARKS");

                    Map<String, Object> t = new LinkedHashMap<>();
                    t.put("schema", tableSchema);
                    t.put("name", tableName);
                    t.put("remarks", remarks);
                    t.put("columns", columns(meta, catalog, tableSchema, tableName));
                    t.put("primaryKeys", primaryKeys(meta, catalog, tableSchema, tableName));
                    t.put("foreignKeys", foreignKeys(meta, catalog, tableSchema, tableName));
                    if (includeIndexes) t.put("indexes", indexes(meta, catalog, tableSchema, tableName));
                    if (includeSampleCounts) t.put("approxRowCount", tryRowCount(conn, tableSchema, tableName));

                    if ("VIEW".equalsIgnoreCase(type)) {
                        views.add(t);
                    } else {
                        tables.add(t);
                    }
                }
            }

            report.put("tables", tables);
            report.put("views", views);

            // Procedures & Functions
            List<Map<String, Object>> procedures = new ArrayList<>();
            try (ResultSet prs = meta.getProcedures(catalog, schemaFilter, "%")) {
                while (prs.next()) {
                    String procSchema = prs.getString("PROCEDURE_SCHEM");
                    String procName = prs.getString("PROCEDURE_NAME");
                    Map<String, Object> p = new LinkedHashMap<>();
                    p.put("schema", procSchema);
                    p.put("name", procName);
                    p.put("remarks", prs.getString("REMARKS"));
                    p.put("columns", procedureColumns(meta, catalog, procSchema, procName));
                    procedures.add(p);
                }
            }

            // If procedures empty (some DBs hide them), attempt vendor-specific fallback
            if (procedures.isEmpty()) {
                procedures = vendorFallbackProcedures(conn, schemaFilter);
            }

            report.put("procedures", procedures);

            // Build relationship graph (table -> list of FKs)
            Map<String, List<Map<String, Object>>> relationships = new LinkedHashMap<>();
            for (Map<String, Object> t : tables) {
                String key = t.get("schema") + "." + t.get("name");
                @SuppressWarnings("unchecked") List<Map<String, Object>> fks = (List<Map<String, Object>>) t.get("foreignKeys");
                relationships.put(key, fks);
            }
            report.put("relationships", relationships);

            model.put("report", report);

            req.setAttribute("model", model);
            req.getRequestDispatcher("/report.jsp").forward(req, resp);
        } catch (Exception e) {
            model.put("error", e.getClass().getSimpleName() + ": " + e.getMessage());
            req.setAttribute("model", model);
            req.getRequestDispatcher("/report.jsp").forward(req, resp);
        }
    }

    private static String opt(String s) { return (s == null || s.trim().isEmpty()) ? null : s.trim(); }

    private static List<Map<String, Object>> columns(DatabaseMetaData meta, String catalog, String schema, String table) throws SQLException {
        List<Map<String, Object>> cols = new ArrayList<>();
        try (ResultSet rs = meta.getColumns(catalog, schema, table, "%")) {
            while (rs.next()) {
                Map<String, Object> c = new LinkedHashMap<>();
                c.put("name", rs.getString("COLUMN_NAME"));
                c.put("type", rs.getString("TYPE_NAME") + optional("(", rs.getString("COLUMN_SIZE"), ")"));
                c.put("nullable", rs.getInt("NULLABLE") == DatabaseMetaData.columnNullable);
                c.put("default", rs.getString("COLUMN_DEF"));
                c.put("ordinal", rs.getInt("ORDINAL_POSITION"));
                cols.add(c);
            }
        }
        cols.sort(Comparator.comparingInt(c -> (Integer) c.get("ordinal")));
        return cols;
    }

    private static List<Map<String, Object>> primaryKeys(DatabaseMetaData meta, String catalog, String schema, String table) throws SQLException {
        List<Map<String, Object>> pks = new ArrayList<>();
        try (ResultSet rs = meta.getPrimaryKeys(catalog, schema, table)) {
            while (rs.next()) {
                Map<String, Object> pk = new LinkedHashMap<>();
                pk.put("name", rs.getString("PK_NAME"));
                pk.put("column", rs.getString("COLUMN_NAME"));
                pk.put("keySeq", rs.getShort("KEY_SEQ"));
                pks.add(pk);
            }
        }
        pks.sort(Comparator.comparingInt(pk -> ((Number) pk.get("keySeq")).intValue()));
        return pks;
    }

    private static List<Map<String, Object>> foreignKeys(DatabaseMetaData meta, String catalog, String schema, String table) throws SQLException {
        List<Map<String, Object>> fks = new ArrayList<>();
        try (ResultSet rs = meta.getImportedKeys(catalog, schema, table)) {
            while (rs.next()) {
                Map<String, Object> fk = new LinkedHashMap<>();
                fk.put("name", rs.getString("FK_NAME"));
                fk.put("fkColumn", rs.getString("FKCOLUMN_NAME"));
                fk.put("pkTable", rs.getString("PKTABLE_SCHEM") + "." + rs.getString("PKTABLE_NAME"));
                fk.put("pkColumn", rs.getString("PKCOLUMN_NAME"));
                fk.put("updateRule", ruleName(rs.getShort("UPDATE_RULE")));
                fk.put("deleteRule", ruleName(rs.getShort("DELETE_RULE")));
                fks.add(fk);
            }
        }
        return fks;
    }

    private static String ruleName(short rule) {
        switch (rule) {
            case DatabaseMetaData.importedKeyCascade: return "CASCADE";
            case DatabaseMetaData.importedKeySetNull: return "SET NULL";
            case DatabaseMetaData.importedKeySetDefault: return "SET DEFAULT";
            case DatabaseMetaData.importedKeyRestrict: return "RESTRICT";
            case DatabaseMetaData.importedKeyNoAction: return "NO ACTION";
            default: return String.valueOf(rule);
        }
    }

    private static List<Map<String, Object>> indexes(DatabaseMetaData meta, String catalog, String schema, String table) throws SQLException {
        List<Map<String, Object>> idxs = new ArrayList<>();
        try (ResultSet rs = meta.getIndexInfo(catalog, schema, table, false, false)) {
            Map<String, Map<String, Object>> byName = new LinkedHashMap<>();
            while (rs.next()) {
                String name = rs.getString("INDEX_NAME");
                if (name == null) name = "<unnamed>";
                Map<String, Object> idx = byName.computeIfAbsent(name, n -> {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("name", n);
                    m.put("unique", !safeBool(rs, "NON_UNIQUE"));
                    try {
						m.put("type", rs.getShort("TYPE"));
					} catch (SQLException e) {
						// TODO Auto-generated catch block
						e.printStackTrace();
					}
                    m.put("columns", new ArrayList<String>());
                    return m;
                });
                @SuppressWarnings("unchecked") List<String> cols = (List<String>) idx.get("columns");
                String col = rs.getString("COLUMN_NAME");
                if (col != null && !cols.contains(col)) cols.add(col);
            }
            idxs.addAll(byName.values());
        }
        return idxs;
    }

    private static boolean safeBool(ResultSet rs, String col) {
        try { return rs.getBoolean(col); } catch (SQLException e) { return false; }
    }

    private static String optional(String prefix, Object value, String suffix) {
        if (value == null) return "";
        String s = String.valueOf(value);
        if (s.isBlank() || s.equals("0")) return "";
        return prefix + s + suffix;
    }

    private static List<Map<String, Object>> procedureColumns(DatabaseMetaData meta, String catalog, String schema, String proc) throws SQLException {
        List<Map<String, Object>> cols = new ArrayList<>();
        try (ResultSet rs = meta.getProcedureColumns(catalog, schema, proc, "%")) {
            while (rs.next()) {
                Map<String, Object> c = new LinkedHashMap<>();
                c.put("column", rs.getString("COLUMN_NAME"));
                c.put("columnType", procColumnType(rs.getShort("COLUMN_TYPE")));
                c.put("dataType", rs.getString("TYPE_NAME"));
                c.put("precision", rs.getInt("PRECISION"));
                c.put("scale", rs.getInt("SCALE"));
                cols.add(c);
            }
        }
        return cols;
    }

    private static String procColumnType(short t) {
        switch (t) {
            case DatabaseMetaData.procedureColumnIn: return "IN";
            case DatabaseMetaData.procedureColumnInOut: return "INOUT";
            case DatabaseMetaData.procedureColumnOut: return "OUT";
            case DatabaseMetaData.procedureColumnReturn: return "RETURN";
            default: return String.valueOf(t);
        }
    }

    private static List<Map<String, Object>> vendorFallbackProcedures(Connection conn, String schema) {
        List<Map<String, Object>> procs = new ArrayList<>();
        try {
            String product = conn.getMetaData().getDatabaseProductName().toLowerCase();
            String sql;
            if (product.contains("postgresql")) {
                sql = "select routine_schema as schema, routine_name as name, routine_type as kind from information_schema.routines" +
                        (schema != null ? " where routine_schema = ?" : "");
            } else if (product.contains("mysql")) {
                sql = "select routine_schema as schema, routine_name as name, routine_type as kind from information_schema.routines" +
                        (schema != null ? " where routine_schema = ?" : "");
            } else if (product.contains("microsoft sql server") || product.contains("sql server")) {
                sql = "select schema_name(schema_id) as schema, name as name, type_desc as kind from sys.objects where type in ('P','PC','FN','TF','IF')" +
                        (schema != null ? " and schema_name(schema_id) = ?" : "");
            } else if (product.contains("oracle")) {
                sql = "select owner as schema, object_name as name, object_type as kind from all_objects where object_type in ('PROCEDURE','FUNCTION')" +
                        (schema != null ? " and owner = ?" : "");
            } else {
                return procs;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                if (schema != null) ps.setString(1, schema);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> m = new LinkedHashMap<>();
                        m.put("schema", rs.getString(1));
                        m.put("name", rs.getString(2));
                        m.put("remarks", rs.getString(3));
                        m.put("columns", Collections.emptyList());
                        procs.add(m);
                    }
                }
            }
        } catch (Exception ignored) {}
        return procs;
    }

    private static Long tryRowCount(Connection conn, String schema, String table) {
        String q = "select count(*) from " + (schema != null ? (schema + ".") : "") + quoteIdent(conn, table);
        try (Statement st = conn.createStatement()) {
            st.setQueryTimeout(10);
            try (ResultSet rs = st.executeQuery(q)) {
                if (rs.next()) return rs.getLong(1);
            }
        } catch (Exception ignored) {}
        return null;
    }

    private static String quoteIdent(Connection conn, String ident) {
        try {
            String q = conn.getMetaData().getIdentifierQuoteString();
            if (q == null || q.trim().isEmpty()) return ident;
            return q + ident + q;
        } catch (SQLException e) {
            return ident;
        }
    }
}