<%@ page contentType="text/html; charset=UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<title>Database Introspector</title>
<style>
body {
	font-family: system-ui, Arial, sans-serif;
	margin: 2rem;
	background: #f9fafb;
	display: flex;
    flex-direction: column; /* Stacks content vertically */
    align-items: center;   /* Centers items horizontally */
    min-height: 90vh;     /* Ensures body takes full viewport height */
    justify-content: center;
}

h1 {
	display: flex;
	align-items: center;
	gap: .8rem;
}

form {
	max-width: 820px;
	background: #fff;
	padding: 1.5rem;
	border-radius: .8rem;
	box-shadow: 0 2px 6px rgba(0, 0, 0, 0.1);
	display: grid;
	grid-template-columns: 1fr 2fr;
	gap: .8rem 1rem;
}

label {
	font-weight: 600;
}

input, select {
	padding: .5rem;
	border: 1px solid #ccc;
	border-radius: .3rem;
}

.row {
	grid-column: 1/-1;
}

.hint {
	color: #555;
	font-size: .9rem;
	margin-bottom: 1rem;
}

button {
	padding: .6rem 1rem;
	background: #2563eb;
	color: #fff;
	border: none;
	border-radius: .4rem;
	cursor: pointer;
}

button:hover {
	background: #1e40af;
}

.db-options {
	display: flex;
	gap: 1.5rem;
	align-items: center;
}

.db-option {
	display: flex;
	flex-direction: column;
	align-items: center;
	font-size: .85rem;
}

.db-option img {
	width: 48px;
	height: 48px;
	object-fit: contain;
	margin-bottom: .3rem;
}
</style>
</head>
<body>
	<h1>Database Introspector</h1>
	<p class="hint">Enter connection details. Credentials are used only
		for this session and not stored.</p>
	<form action="report" method="post">
		<label for="vendor">Vendor</label>
		<div class="db-options">
			<label class="db-option"> <input type="radio" name="vendor"
				value="mysql" required> <img src="images/mysql.png"
				alt="MySQL" /> MySQL
			</label> <label class="db-option"> <input type="radio" name="vendor"
				value="postgresql"> <img src="images/postgresql.png"
				alt="PostgreSQL" /> PostgreSQL
			</label> <label class="db-option"> <input type="radio" name="vendor"
				value="sqlserver"> <img src="images/sqlserver.png"
				alt="SQL Server" /> SQL Server
			</label> <label class="db-option"> <input type="radio" name="vendor"
				value="oracle"> <img src="images/oracle.png" alt="Oracle" />
				Oracle
			</label>
		</div>


		<label for="host">Host</label> <input id="host" name="host" required
			placeholder="e.g., db.example.com" /> <label for="port">Port</label>
		<input id="port" name="port" required placeholder="e.g., 5432" /> <label
			for="database">Database / Service</label> <input id="database"
			name="database" required
			placeholder="DB name (or Oracle service/SID)" /> <label for="schema">Schema
			(optional)</label> <input id="schema" name="schema"
			placeholder="e.g., public or dbo" /> <label for="user">User</label>
		<input id="user" name="user" required /> <label for="password">Password</label>
		<input id="password" name="password" type="password" required /> <label
			for="encrypt">SSL</label> <select id="encrypt" name="encrypt">
			<option value="default" selected>Default</option>
			<option value="require">Require</option>
			<option value="disable">Disable</option>
		</select>


		<div class="row">
			<label><input type="checkbox" name="includeIndexes" checked />
				Include indexes</label> <label style="margin-left: 2rem;"><input
				type="checkbox" name="includeSampleCounts" /> Include row counts
				(may be slow)</label>
		</div>


		<div class="row">
			<button type="submit">Generate Report</button>
		</div>
	</form>
</body>
</html>