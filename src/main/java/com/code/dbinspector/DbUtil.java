package com.code.dbinspector;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public class DbUtil {
	public enum Vendor {
		MYSQL, POSTGRESQL, SQLSERVER, ORACLE
	}

	public static Vendor parseVendor(String v) {
		switch (v.toLowerCase()) {
		case "mysql":
			return Vendor.MYSQL;
		case "postgresql":
			return Vendor.POSTGRESQL;
		case "sqlserver":
			return Vendor.SQLSERVER;
		case "oracle":
			return Vendor.ORACLE;
		default:
			throw new IllegalArgumentException("Unsupported vendor: " + v);
		}
	}

	public static Connection connect(Vendor vendor, String host, String port, String database, String user,
			String password, String schema, String encryptMode) throws SQLException {
		String url;
		Properties props = new Properties();
		props.setProperty("user", user);
		props.setProperty("password", password);

		try {
			switch (vendor) {
			case MYSQL:
				Class.forName("com.mysql.cj.jdbc.Driver");
				boolean requireSSL = "require".equalsIgnoreCase(encryptMode);
				boolean disableSSL = "disable".equalsIgnoreCase(encryptMode);
				url = String.format("jdbc:mysql://%s:%s/%s?%s", host, port, database,
						disableSSL ? "useSSL=false" : (requireSSL ? "useSSL=true&requireSSL=true" : "useSSL=true"));
				break;
			case POSTGRESQL:
				Class.forName("org.postgresql.Driver");
				String sslmode = "disable".equalsIgnoreCase(encryptMode) ? "disable"
						: ("require".equalsIgnoreCase(encryptMode) ? "require" : "prefer");
				url = String.format("jdbc:postgresql://%s:%s/%s?sslmode=%s", host, port, database, sslmode);
				break;
			case SQLSERVER:
				Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
				boolean enc = !"disable".equalsIgnoreCase(encryptMode);
				url = String.format("jdbc:sqlserver://%s:%s;databaseName=%s;encrypt=%s;trustServerCertificate=true",
						host, port, database, enc ? "true" : "false");
				break;
			case ORACLE:
				Class.forName("oracle.jdbc.OracleDriver");
				url = String.format("jdbc:oracle:thin:@//%s:%s/%s", host, port, database);
				break;
			default:
				throw new IllegalArgumentException("Unsupported vendor");
			}
		} catch (ClassNotFoundException e) {
			throw new SQLException("JDBC Driver not found for vendor " + vendor + ": " + e.getMessage(), e);
		}

		Connection conn = DriverManager.getConnection(url, props);
		if (schema != null && !schema.isBlank()) {
			try {
				conn.setSchema(schema);
			} catch (Throwable ignored) {
			}
		}
		return conn;
	}
}