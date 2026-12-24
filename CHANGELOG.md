[1.1.7]

- Upstream dbgate 7.3.7 to 7.4.0.
- Security: upstream's release notes say "Addressed multiple security issues" without naming them. From the commits:
  - Result sets are now tied to the user who created them, so another signed-in user who learns the id can no longer
    read the rows (GHSA-xjfh-5q49-39f5).
  - Query statistics and database login test results are now sent only to the browser tab that asked, not to every
    event stream (GHSA-xjfh-5q49-39f5, GHSA-297r-vfh5-2xqc).
  - A crafted `__proto__` key in a JSON script could read and write arbitrary files; fixed (GHSA-3c4w-gp54-phvr).
  - MongoDB: a crafted collection name could run code on the DbGate server with export rights only; fixed
    (GHSA-9934-rfjh-39m3).
- Table charts and PNG/SVG chart export are added upstream as Premium features; they are not part of this community
  package.
- The data grid toolbar shows all its buttons as soon as a table is opened.
- Base image cloudron/base 6.0.3.

[1.1.6]

- Base image cloudron/base 6.0.2 (Ubuntu security updates).
- Node.js 24.24.0 (upstream security release of 7 December 2026).
- Upstream dbgate is unchanged at 7.3.7.

[1.1.5]

- Upstream dbgate 7.3.6 to 7.3.7.
- Node.js 24.22.1 to 24.22.3, a security release of 2026-11-11 (HTTP/2, TLS and others).
- Data grid rows can be copied as a Markdown table (issue #1634).
- MySQL and MariaDB: a new advanced connection option enables the cleartext password plugin, for servers that
  require it (for example PAM or LDAP sign-in). It is off unless you tick it; use it only with SSL.
- JSONL rows containing the characters U+2028, U+2029 or U+0085 are no longer split into several rows
  (issue #1636).
- Environment variables ending in `_FILE` in `/app/data/env` (issue #1626): standard file path variables such as
  `SSL_CERT_FILE` and `AWS_CONFIG_FILE` are now passed through instead of being read as secrets. A secret file
  larger than 64 KiB is now rejected, and DbGate then refuses to start, as it already does for a file it cannot
  read. To recover, put the app in recovery mode and correct or remove the variable in `/app/data/env`. This package
  sets no such variable itself.
- SQL Server columns whose user-defined type the login cannot see are no longer missing.
- Cassandra SSL options are now passed to the client.
- Fixed the position of the in-cell dropdown in the data grid after scrolling, and a splitter drawn over dialogs.
- Security: no security fixes are listed in the 7.3.7 release notes.

[1.1.4]

- Upstream dbgate 7.3.3 to 7.3.6 (7.3.4, 7.3.5 and 7.3.6).
- Excel export and import no longer fail with "cannot save file" (issue #1610).
- Duplicate database connection processes could close a live connection; fixed (issue #1621).
- MySQL and MariaDB: changing a column (CHANGE/MODIFY COLUMN) no longer drops parts of the column definition
  or wrongly quotes expression defaults. Spatial column SRIDs are now supported in column definitions and
  schema analysis.
- The table editor can reorder columns by drag and drop (MySQL, MariaDB, ClickHouse, Firebird).
- Environment variables ending in `_FILE` (Docker secrets) are now supported upstream. If one is set in
  `/app/data/env` and its file cannot be read, DbGate now refuses to start. This package sets none itself.
- Browser storage is now kept separate for each web root, so several DbGate instances can share one domain.
- Security: no security fixes are listed in the 7.3.4, 7.3.5 or 7.3.6 release notes.

[1.1.3]
- SQLite connections work again. Release 1.1.2 shipped a SQLite engine built for a different Node.js ABI than the runtime (127 against 137), so opening a SQLite database failed with "Database connection closed". Connections to other engines were unaffected.

- Upstream dbgate 7.3.2 to 7.3.3. Refreshed light and dark themes, buttons, menus and dialogs, fixes for
  Redis key counts and stream pagination, disabled MongoDB column filters still being applied, export
  downloads failing when the workspace is in a hidden directory, and failed SSH tunnel connections leaving
  background processes running and using excessive memory (issue #1605).
- Security: upstream 7.3.3 "addressed multiple security issues" (no detail published in the release notes).

[1.1.2]

- Base image cloudron/base 6.0.0 to 6.0.1: Ubuntu security updates, including the removal of the
  compromised eMudhra emSign ECC Root CA - G3 from the trusted certificates.
- Node.js 24.19.0 to 24.22.1 (security release).

[1.1.1]

- Base image cloudron/base 5.1.0 to 6.0.0 (Ubuntu 26.04). Base 6 ships no Node, so the package now
  brings its own: Node 24.19.0, the same version the base supplied before, at the same path.
- Upstream dbgate 7.3.0 to 7.3.2.
- Security: upstream 7.3.1 "addressed multiple security issues" (no detail published), and 7.3.2
  adds standard permission checks and database restrictions to built-in backup and restore.
- Built-in backup and restore for MySQL, MariaDB, Redis and SQLite, without external tools.
- New setting: USAGE_ANALYTICS controls usage analytics.

[1.1.0]

- Upstream dbgate 7.2.6 to 7.3.0.
- Cloudflare D1 support (new feature, Premium tier)
- Google sign-in with optional access restrictions and role synchronisation based on Google groups (Team Premium)
- Optional anonymous usage analytics with a consent prompt and toggle in Settings
- Improved protection of database connection credentials
- New settings: GOOGLE_SIGN_IN_ENABLED, GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, ANALYTICS_CONSENT
- Base image cloudron/base 5.0.0 to 5.1.0: the Ubuntu 24.04.4 point release, with its OS security
  updates. Same Ubuntu 24.04 release and glibc 2.39.
- DbGate now runs on Node.js 24.19.0 (was 22.14.0): base 5.1.0 ships Node 24 and no longer puts it
  on PATH, so the package now points to it explicitly.

[1.0.3]

- Update DbGate community edition 7.2.5 -> 7.2.6
- Upstream: routine features and fixes
- No breaking or migration changes in this release
- No packaging changes: auth topology, workspace layout and secrets handling unchanged; base and built images digest-pinned

[1.0.2]

- DbGate 7.2.5, which is a security release despite not saying so: export file writes are restricted to managed directories and symlink-based path escapes are blocked, SSRF and local file reads are prevented in remote text and JSON Lines downloads, plugin package names and command dispatch are validated, and generated script comments and directives are sanitised against code injection
- Also fixed upstream: SQLite and LibSQL bigint values keep their precision, and an npm install failure from a dbgate-pg-dumper version mismatch

[1.0.1]

- Update DbGate community edition 7.2.3 -> 7.2.4 (upstream release 2026-08-04)
- Upstream: built-in PostgreSQL backup and restore without external tools; improved Firebird metadata loading; fixes for MySQL/MariaDB system views and MongoDB filters
- No packaging changes: auth topology, workspace layout and secrets handling unchanged; base and built images digest-pinned

[1.0.0]

- Initial release
- DbGate community edition 7.2.3 (upstream release 2026-07-20)
- Cloudron single sign-on via OpenID Connect, with a generated local login when installed without SSO
- Thirteen bundled database engines: PostgreSQL, MySQL, MariaDB, SQL Server, Oracle, MongoDB, Redis, SQLite, CockroachDB, ClickHouse, Cassandra, DuckDB, Firebird
- Workspace, saved connections and encryption key persisted under /app/data and covered by Cloudron backups
- Optional read-only MCP server for AI agents (set MCP_TOKEN in /app/data/env)
