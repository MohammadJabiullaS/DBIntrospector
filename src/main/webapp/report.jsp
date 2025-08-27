<%@ page contentType="text/html; charset=UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>
<%@ page contentType="text/html; charset=UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>
<!DOCTYPE html>
<html>
<head>
<title>Schema Report</title>
<meta name="viewport" content="width=device-width, initial-scale=1" />
<style>
:root { -
	-bg: #0f172a; /* slate-900 */ -
	-bg-soft: #111827; /* gray-900 */ -
	-card: #0b1222; /* deep navy */ -
	-card-2: #111827; -
	-text: #e5e7eb; /* gray-200 */ -
	-muted: #9ca3af; /* gray-400 */ -
	-primary: #38bdf8; /* sky-400 */ -
	-accent: #22c55e; /* green-500 */ -
	-warn: #f59e0b; /* amber-500 */ -
	-border: #1f2937; /* gray-800 */ -
	-chip: #0ea5e9; /* sky-500 */
}

* {
	box-sizing: border-box
}

html, body {
	height: 100%
}

body {
	margin: 0;
	font-family: ui-sans-serif, system-ui, -apple-system, Segoe UI, Roboto,
		Arial;
	color: var(- -text);
	background: radial-gradient(1000px 600px at 10% 0%, #0a1220 0%, var(- -bg)
		50%), radial-gradient(1000px 600px at 90% -10%, #0a1a2e 0%, var(- -bg)
		50%), var(- -bg);
	padding: 2rem;

}

.container {
	max-width: 1100px;
	margin: 0 auto;
}

.card {
	background: linear-gradient(180deg, rgba(255, 255, 255, 0.03),
		rgba(255, 255, 255, 0.01));
	border: 1px solid var(- -border);
	border-radius: 16px;
	padding: 24px;
	box-shadow: 0 10px 30px rgba(0, 0, 0, 0.25);
}

.header {
	display: flex;
	align-items: center;
	gap: 16px;
}

.logo {
	width: 56px;
	height: 56px;
	object-fit: contain;
	filter: drop-shadow(0 4px 10px rgba(0, 0, 0, .4));
}

.title {
	font-size: 1.8rem;
	margin: 0;
}

.subtitle {
	margin: .2rem 0 0;
	color: var(- -muted);
}

.meta {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
	gap: 12px;
	margin-top: 16px;
}

.meta .item {
	background: var(- -card-2);
	border: 1px solid var(- -border);
	padding: 10px 12px;
	border-radius: 10px;
}

.meta .label {
	color: var(- -muted);
	font-size: .85rem;
}

.meta .value {
	font-weight: 600;
	color: var(- -text);
}

h2 {
	margin: 28px 0 10px;
	font-size: 1.4rem;
}

h3 {
	margin: 18px 0 10px;
	font-size: 1.1rem;
}

h4 {
	margin: 12px 0 8px;
	font-size: 1rem;
	color: var(- -primary);
}

table {
	width: 100%;
	border-collapse: collapse;
	margin: .5rem 0 1rem;
	font-size: .95rem;
}

thead th {
	position: sticky;
	top: 0;
	background: #0f1a2d;
}

th, td {
	border: 1px solid var(- -border);
	padding: .55rem .6rem;
	text-align: left;
}

th {
	color: #cbd5e1;
	background: linear-gradient(180deg, #0f1a2d, #0b1424);
}

tr:nth-child(even) {
	background: rgba(255, 255, 255, 0.02);
}

code {
	background: #0b1222;
	border: 1px solid var(- -border);
	padding: .05rem .35rem;
	border-radius: 6px;
	color:#e6ffff;
}

.chip {
	display: inline-block;
	padding: .15rem .5rem;
	border-radius: 999px;
	border: 1px solid var(- -border);
	background: #0b1a2c;
	color: #bae6fd;
	font-size: .8rem;
}

.badge {
	display: inline-block;
	padding: .15rem .45rem;
	border-radius: 6px;
	font-size: .75rem;
	background: #0b1f15;
	color: #86efac;
	border: 1px solid #134e4a;
}

.warn {
	color: var(- -warn);
}

.section {
	margin-top: 22px;
}

.divider {
	height: 1px;
	background: var(- -border);
	margin: 16px 0;
}

.actions {
	margin-top: 12px
}

.button {
	display: inline-block;
	padding: .55rem .9rem;
	border-radius: 8px;
	background: var(- -primary);
	color: #00111a;
	text-decoration: none;
	font-weight: 700;
}

a {
	color: #93c5fd
}
</style>
</head>
<body>
	<div class="container">
		<div class="card">
			<jsp:useBean id="model" scope="request" type="java.util.Map" />

			<!-- derive vendor + logo path from db product name -->
			<c:set var="product" value="${model.dbProduct}" />
			<c:choose>
				<c:when test="${fn:containsIgnoreCase(product,'postgres')}">
					<c:set var="vendorName" value="PostgreSQL" />
					<c:set var="vendorLogo" value="images/postgresql.png" />
				</c:when>
				<c:when test="${fn:containsIgnoreCase(product,'mysql')}">
					<c:set var="vendorName" value="MySQL" />
					<c:set var="vendorLogo" value="images/mysql.png" />
				</c:when>
				<c:when test="${fn:containsIgnoreCase(product,'sql server')}">
					<c:set var="vendorName" value="Microsoft SQL Server" />
					<c:set var="vendorLogo" value="images/sqlserver.png" />
				</c:when>
				<c:when test="${fn:containsIgnoreCase(product,'oracle')}">
					<c:set var="vendorName" value="Oracle Database" />
					<c:set var="vendorLogo" value="images/oracle.png" />
				</c:when>
				<c:otherwise>
					<c:set var="vendorName" value="Database" />
					<c:set var="vendorLogo" value="images/db-generic.png" />
				</c:otherwise>
			</c:choose>

			<div class="header">
				<img class="logo" src="${vendorLogo}" alt="${vendorName}" />
				<div>
					<h1 class="title">${vendorName}Schema Report</h1>
					<p class="subtitle">
						Generated for <span class="chip">${empty model.schema ? 'default schema' : model.schema}</span>
					</p>
				</div>
			</div>

			<div class="meta">
				<div class="item">
					<div class="label">Product</div>
					<div class="value">${model.dbProduct}</div>
				</div>
				<div class="item">
					<div class="label">Version</div>
					<div class="value">${model.dbVersion}</div>
				</div>
				<div class="item">
					<div class="label">User</div>
					<div class="value">${model.username}</div>
				</div>
				<div class="item">
					<div class="label">URL</div>
					<div class="value">
						<code>${model.url}</code>
					</div>
				</div>
				<div class="item">
					<div class="label">Driver</div>
					<div class="value">${model.driver}</div>
				</div>
			</div>

			<c:set var="report" value="${model.report}" />

			<div class="section">
				<h2>
					Tables <span class="badge">${fn:length(report.tables)}</span>
				</h2>
				<c:forEach items="${report.tables}" var="t">
					<h3>${t.schema}.${t.name}</h3>
					<c:if test="${t.remarks != null}">
						<p style="color: var(- -muted)">${t.remarks}</p>
					</c:if>

					<table>
						<thead>
							<tr>
								<th>#</th>
								<th>Column</th>
								<th>Type</th>
								<th>Nullable</th>
								<th>Default</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach items="${t.columns}" var="c" varStatus="s">
								<tr>
									<td>${s.index + 1}</td>
									<td><code>${c.name}</code></td>
									<td>${c.type}</td>
									<td><c:choose>
											<c:when test="${c.nullable}">YES</c:when>
											<c:otherwise>NO</c:otherwise>
										</c:choose></td>
									<td><code>${c['default']}</code></td>
								</tr>
							</c:forEach>
						</tbody>
					</table>

					<c:if test="${not empty t.primaryKeys}">
						<h4>Primary Key</h4>
						<ul>
							<c:forEach items="${t.primaryKeys}" var="pk">
								<li><span class="chip">${pk.name}</span> — <code>${pk.column}</code></li>
							</c:forEach>
						</ul>
					</c:if>

					<c:if test="${not empty t.foreignKeys}">
						<h4>Foreign Keys</h4>
						<ul>
							<c:forEach items="${t.foreignKeys}" var="fk">
								<li><strong>${fk.name}</strong>: <code>${fk.fkColumn}</code>
									→ ${fk.pkTable}(<code>${fk.pkColumn}</code>) <span class="chip">upd
										${fk.updateRule}</span> <span class="chip">del
										${fk.deleteRule}</span></li>
							</c:forEach>
						</ul>
					</c:if>

					<c:if test="${not empty t.indexes}">
						<h4>Indexes</h4>
						<table>
							<thead>
								<tr>
									<th>Name</th>
									<th>Unique</th>
									<th>Columns</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach items="${t.indexes}" var="ix">
									<tr>
										<td>${ix.name}</td>
										<td><c:choose>
												<c:when test="${ix.unique}">
													<span class="badge">YES</span>
												</c:when>
												<c:otherwise>NO</c:otherwise>
											</c:choose></td>
										<td><c:forEach items="${ix.columns}" var="cc"
												varStatus="cs">
												<code>${cc}</code>
												<c:if test="${!cs.last}">, </c:if>
											</c:forEach></td>
									</tr>
								</c:forEach>
							</tbody>
						</table>
					</c:if>

					<c:if test="${t.approxRowCount != null}">
						<p>
							<strong>Approx Row Count:</strong> ${t.approxRowCount}
						</p>
					</c:if>
					<div class="divider"></div>
				</c:forEach>
			</div>

			<div class="section">
				<h2>
					Views <span class="badge">${fn:length(report.views)}</span>
				</h2>
				<c:forEach items="${report.views}" var="v">
					<h3>${v.schema}.${v.name}</h3>
					<c:if test="${v.remarks != null}">
						<p style="color: var(- -muted)">${v.remarks}</p>
					</c:if>
					<table>
						<thead>
							<tr>
								<th>#</th>
								<th>Column</th>
								<th>Type</th>
								<th>Nullable</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach items="${v.columns}" var="c" varStatus="s">
								<tr>
									<td>${s.index + 1}</td>
									<td><code>${c.name}</code></td>
									<td>${c.type}</td>
									<td>${c.nullable ? 'YES' : 'NO'}</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
					<div class="divider"></div>
				</c:forEach>
			</div>

			<div class="section">
				<h2>Stored Procedures / Functions</h2>
				<c:if test="${empty report.procedures}">
					<p class="warn">
						<em>No procedures detected (or permissions restricted).</em>
					</p>
				</c:if>
				<c:forEach items="${report.procedures}" var="p">
					<h3>${p.schema}.${p.name}</h3>
					<c:if test="${p.remarks != null}">
						<p style="color: var(- -muted)">${p.remarks}</p>
					</c:if>
					<c:choose>
						<c:when test="${empty p.columns}">
							<p>
								<em>No parameter metadata available.</em>
							</p>
						</c:when>
						<c:otherwise>
							<table>
								<thead>
									<tr>
										<th>Parameter</th>
										<th>Mode</th>
										<th>Type</th>
										<th>Precision</th>
										<th>Scale</th>
									</tr>
								</thead>
								<tbody>
									<c:forEach items="${p.columns}" var="pc">
										<tr>
											<td><code>${pc.column}</code></td>
											<td>${pc.columnType}</td>
											<td>${pc.dataType}</td>
											<td>${pc.precision}</td>
											<td>${pc.scale}</td>
										</tr>
									</c:forEach>
								</tbody>
							</table>
						</c:otherwise>
					</c:choose>
					<div class="divider"></div>
				</c:forEach>
			</div>

			<div class="section">
				<h2>Table Relationships</h2>
				<p>Each table and its outgoing foreign keys:</p>
				<ul>
					<c:forEach items="${report.relationships}" var="entry">
						<li><strong>${entry.key}</strong>
							<ul>
								<c:forEach items="${entry.value}" var="fk">
									<li>${fk.fkColumn}→ ${fk.pkTable}(${fk.pkColumn})</li>
								</c:forEach>
							</ul></li>
					</c:forEach>
				</ul>
			</div>

			<div class="actions">
				<a class="button" href="index.jsp">New Connection</a>
			</div>
		</div>
	</div>
</body>
</html>