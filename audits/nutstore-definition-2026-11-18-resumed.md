# Nutstore definition audit worker report

**Status: critical-found; the user authorized queue continuation.** Reviewed
2026-11-18 UTC in dedicated trusted checkout
`a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`. The target is
`definition/home/pkgs/nutstore.nix`, SHA256
`62854de183e38ba23c783470a6b3a4b96f19543f91240982fdb2f5b57d6ced63`; declared
Nutstore `6.4.3`. The fixed archive is
`/nix/store/yrsnp747xgikz98s2havzkb170q3qs58-nutstore_linux_dist_x86_64.tar.gz`,
SHA256 `b06dcdad64cfd63a0aced90d75dcf3f31d713d583da9920a94a23bb48c3fdb12`,
matching the definition's SRI
`sha256-sG3NrWTP1joKztkNddzz8x1xPVg9qZIKlKI7tIw/2xI=`. No Nutstore or repository
code was executed.

The checkout's `AGENTS.md`, `flake.nix`, package definition, and archive entries
were inspected as data; no malicious control file was found. No existing blocked
worker report or scanner evidence was present in this checkout or accessible
`~/tmp`; the repository ledger has only a template. The stated prior blocked
result and scanner gap receive no coverage credit. The newer `df1ae4c` is
outside this checkout and was not used to infer a changed target.

## Critical finding: unauthenticated loopback command execution across local users

The extracted `bin/nutstore-pydaemon.py` binds TCP `localhost:19645` (lines
488-491) and accepts newline-delimited commands without peer authentication
(lines 493-514). Its `upgrade` branch (lines 583-601) passes the caller's
archive path to `upgrade()` (lines 476-481), which interpolates it into
`os.system('tar xzf "%s" ...')` without escaping and then attempts to `execv`
the extracted `bin/runtime_upgrade`. A command-bearing quote in the archive path
can therefore execute code as the Nutstore user, even if the archive extraction
or later `execv` fails. The same unauthenticated listener exposes `open` and
`set_folder_icon` paths that interpolate caller-controlled strings into
`os.system` commands (lines 122-136, 438-463, 517-527, 549-560). This is direct
code evidence; no exploit was run. The bundled `runtime_upgrade` uses
`#!/bin/bash`, and `/bin/bash` is absent in this NixOS sandbox, so that
particular `execv` route may fail here; it is not needed for the shell injection
route.

**Prerequisites:** the daemon is running; another local user or process can
connect to the shared loopback port; the attacker submits a command-bearing path
to the `upgrade` request. **Impact:** code execution with the daemon user's
files, sync data, credentials, desktop session access, and network privileges.
**Severity:** critical least-privilege boundary violation on a multi-user host.
**Recommended action:** do not launch this version until the IPC endpoint
authenticates the caller or is replaced by a user-private Unix socket, and
remove shell execution of caller-controlled strings. Independently disable or
constrain the updater. The package wrapper does not impose a filesystem,
network, or IPC sandbox.

## High finding: pinned package can defer to mutable self-update code

At startup, `bin/nutstore-pydaemon.py` lines 663-680 prefers
`~/.nutstore/dist/bin/nutstore-pydaemon.py` over the Nix store script when
present, using `/usr/bin/python3` via `os.execve`. The archive's
`bin/runtime_upgrade` removes and repopulates `~/.nutstore/dist` from an update
tarball and starts its Python daemon. The Nix definition copies these scripts
unchanged and wraps the initial Python entry point; it does not disable this
preference or update path. **Prerequisites:** a prior update or other write to
this user-owned directory and a launch from the packaged desktop entry.
**Impact:** subsequent launches may run code outside the pinned derivation and
its dependency set; the hardcoded interpreter may also fail on NixOS.
**Recommended action:** disable the bundled updater and mutable-script
preference for this package, or validate and pin every update before execution.
This finding is about package integrity; the critical IPC path above is
sufficient for immediate action.

## Packaging and exposure

`home/pkgs/nutstore.nix` uses a fixed HTTPS fetch and hash, `autoPatchelfHook`,
a Python/PyGObject wrapper, and the packaged desktop entry rewritten to
`Exec=nutstore`. Its install phase copies the full archive, including executable
upgrade and installer scripts, then extracts native `.so` files from the JAR.
The archive's autostart desktop entry and `install_core.sh` are copied under
`share/nutstore` but are not installed into `~/.config/autostart` by this
derivation. The GUI client is selected through `home/modules/gui-clients.nix`;
no privileged service, setuid mode, or NixOS activation was found in this
package path. The runtime has ordinary user access to selected sync folders and
`~/.nutstore`, session IPC/GUI resources, and unrestricted network access;
configuration names `app.jianguoyun.com`, `www.jianguoyun.com`, and an
error-reporting Sentry endpoint. Heap dumps and logs are directed to
`~/.nutstore/logs`; sync content or secrets could appear in those artifacts.
Bundled scripts also include `install_core.sh`, `runtime_bootstrap`, and
`increase_inotify_limit.sh`; the last changes sysctl state if manually run with
privilege, but this package does not invoke it. A publisher signature, upstream
source, and independent source-to-release comparison were unavailable. The fixed
hash establishes artifact identity only.

## Scanner result and limits

Trivy 0.72.0 scanned a CycloneDX SBOM built from all 33 Maven `pom.properties`
entries embedded in the actual client JAR. The vulnerability database was
updated 2026-11-17 19:04:24 UTC and downloaded 2026-11-18 04:47:34 UTC. The
supported SBOM scan exited 0 and recognized 33 packages, finding 19 critical, 65
high, 33 medium, and 3 low matches. An initial archive filesystem scan
recognized no dependency files, and a direct POM scan failed with Maven HTTP
429; neither is counted as clean. Exact commands, times, inputs, exits, and
sanitized evidence are in
[scanner evidence](nutstore-definition-2026-11-18-resumed-scanner.txt);
[JSON output](nutstore-definition-2026-11-18-trivy.json) and the
[SBOM](nutstore-definition-2026-11-18-sbom.json) are archived here and remain in
the checkout.

The high and critical matches below are **component/version matches**, not
demonstrated exploits. Each row records its advisory title as evidence and a
conditional prerequisite; vulnerable code use and attacker reachability were not
established. All medium and low matches were skipped in aggregate. The Maven
scan does not cover the bundled JRE, native libraries, Python, or front-end
bundles. Coverage remains partial beyond the critical finding, and this
workspace is retained. The user already authorized continuation of the ordered
queue after critical notifications.

### Individual high and critical scanner matches

| Severity | Advisory        | Component/version                                 | Advisory evidence                                                                                                                                                              | Exploit prerequisite (unverified)                                              |
| -------- | --------------- | ------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------ |
| CRITICAL | CVE-2018-19360  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: improper polymorphic deserialization in axis2-transport-jms class                                                                                            | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2018-19361  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: improper polymorphic deserialization in openjpa class                                                                                                        | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2018-19362  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: improper polymorphic deserialization in jboss-common-core class                                                                                              | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2019-14379  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: default typing mishandling leading to remote code execution                                                                                                  | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2019-14540  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in com.zaxxer.hikari.HikariConfig                                                                                                      | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2019-16335  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in com.zaxxer.hikari.HikariDataSource                                                                                                  | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2019-16942  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in org.apache.commons.dbcp.datasources.*                                                                                               | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2019-16943  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in com.p6spy.engine.spy.P6DataSource                                                                                                   | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2019-17267  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in classes of the ehcache package                                                                                                      | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2019-17531  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in org.apache.log4j.receivers.db.*                                                                                                     | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2019-20330  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: lacks certain net.sf.ehcache blocking                                                                                                                        | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2020-8840   | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Lacks certain xbean-reflect/JNDI blocking                                                                                                                    | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2020-9546   | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in shaded-hikari-config                                                                                                                | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2020-9547   | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in ibatis-sqlmap                                                                                                                       | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2020-9548   | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in anteros-core                                                                                                                        | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| CRITICAL | CVE-2026-75595  | io.netty:netty-handler 4.1.107.Final              | io.netty/netty-handler: Netty: SNI Routing Bypass via Fragmented TLS ClientHello Causing Fallback to Default SslContext                                                        | Untrusted network data reaches affected Netty handler                          |
| CRITICAL | CVE-2019-17571  | log4j:log4j 1.2.17                                | log4j: deserialization of untrusted data in SocketServer                                                                                                                       | Named Log4j utility/appender is enabled and receives attacker input            |
| CRITICAL | CVE-2022-23305  | log4j:log4j 1.2.17                                | log4j: SQL injection in Log4j 1.x when application is configured to use JDBCAppender                                                                                           | Named Log4j utility/appender is enabled and receives attacker input            |
| CRITICAL | CVE-2022-23307  | log4j:log4j 1.2.17                                | log4j: Unsafe deserialization flaw in Chainsaw log viewer                                                                                                                      | Named Log4j utility/appender is enabled and receives attacker input            |
| HIGH     | CVE-2025-52999  | com.fasterxml.jackson.core:jackson-core 2.9.7     | com.fasterxml.jackson.core/jackson-core: jackson-core Potential StackoverflowError                                                                                             | Untrusted JSON reaches affected parser path                                    |
| HIGH     | CVE-2026-68494  | com.fasterxml.jackson.core:jackson-core 2.9.7     | com.fasterxml.jackson.core/jackson-core: tools.jackson.core/jackson-core: jackson-core: Denial of Service via incomplete fix in async JSON parser                              | Untrusted JSON reaches affected parser path                                    |
| HIGH     | CVE-2026-89425  | com.fasterxml.jackson.core:jackson-core 2.9.7     | com.fasterxml.jackson.core/jackson-core: Jackson-core: Denial of Service via unbounded StringBuilder growth during malformed token processing                                  | Untrusted JSON reaches affected parser path                                    |
| HIGH     | CVE-2019-12086  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: polymorphic typing issue allows attacker to read arbitrary local files on the server.                                                                        | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2019-14439  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Polymorphic typing issue related to logback/JNDI                                                                                                             | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2019-14892  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in classes of the commons-configuration package                                                                                        | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2019-14893  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in classes of the xalan package                                                                                                        | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-10650  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | A deserialization flaw was discovered in jackson-databind through 2.9. ...                                                                                                     | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-10672  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing which could result in remote command execution                                           | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-10673  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing which could result in remote command execution                                           | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-10968  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in org.aoju.bus.proxy.provider.*.RmiProvider                                                                                           | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-10969  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in javax.swing.JEditorPane                                                                                                             | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-11111  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in org.apache.activemq.jms.pool.XaPooledConnectionFactory                                                                              | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-11112  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in org.apache.commons.proxy.provider.remoting.RmiProvider                                                                              | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-11113  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in org.apache.openjpa.ee.WASRegistryManagedRuntime                                                                                     | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-11619  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in org.springframework:spring-aop                                                                                                      | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-11620  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in commons-jelly:commons-jelly                                                                                                         | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-14060  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: serialization in oadd.org.apache.xalan.lib.sql.JNDIConnectionPool                                                                                            | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-14061  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: serialization in weblogic/oracle-aqjms                                                                                                                       | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-14062  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: serialization in com.sun.org.apache.xalan.internal.lib.sql.JNDIConnectionPool                                                                                | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-14195  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: serialization in org.jsecurity.realm.jndi.JndiRealmFactory                                                                                                   | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-24616  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to br.com.anteros.dbcp.AnterosDBCPDataSource                                    | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-24750  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: Serialization gadgets in com.pastdev.httpcomponents.configuration.JndiConfiguration                                                                          | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-25649  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: FasterXML DOMDeserializer insecure entity expansion is vulnerable to XML external entity (XXE)                                                               | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-35490  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.apache.commons.dbcp2.datasources.PerUserPoolDataSource                   | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-35491  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.apache.commons.dbcp2.datasources.SharedPoolDataSource                    | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-35728  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to com.oracle.wls.shaded.org.apache.xalan.lib.sql.JNDIConnectionPool            | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36179  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to oadd.org.apache.commons.dbcp.cpdsadapter.DriverAdapterCPDS                   | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36180  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.apache.commons.dbcp2.cpdsadapter.DriverAdapterCPDS                       | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36181  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.apache.tomcat.dbcp.dbcp.cpdsadapter.DriverAdapterCPDS                    | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36182  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.apache.tomcat.dbcp.dbcp2.cpdsadapter.DriverAdapterCPDS                   | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36183  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.docx4j.org.apache.xalan.lib.sql.JNDIConnectionPool                       | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36184  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.apache.tomcat.dbcp.dbcp2.datasources.PerUserPoolDataSource               | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36185  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.apache.tomcat.dbcp.dbcp2.datasources.SharedPoolDataSource                | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36186  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.apache.tomcat.dbcp.dbcp.datasources.PerUserPoolDataSource                | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36187  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to org.apache.tomcat.dbcp.dbcp.datasources.SharedPoolDataSource                 | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36188  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to com.newrelic.agent.deps.ch.qos.logback.core.db.JNDIConnectionSource          | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36189  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to com.newrelic.agent.deps.ch.qos.logback.core.db.DriverManagerConnectionSource | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2020-36518  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: denial of service via a large depth of nested objects                                                                                                        | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2021-20190  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: mishandles the interaction between serialization gadgets and typing, related to javax.swing                                                                  | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2022-42003  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: deep wrapper array nesting wrt UNWRAP_SINGLE_VALUE_ARRAYS                                                                                                    | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2022-42004  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: use of deeply nested arrays                                                                                                                                  | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2026-91776  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | jackson-databind: com.fasterxml.jackson/jackson-core: jackson-databind: Denial of Service via unbounded cache growth in TypeDeserializerBase                                   | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2026-91777  | com.fasterxml.jackson.core:jackson-databind 2.9.7 | com.fasterxml.jackson.core/jackson-databind: tools.jackson.core:jackson-databind: Jackson-databind: Denial of Service via quadratic forward-reference completion               | Untrusted JSON reaches polymorphic deserialization and named gadget is present |
| HIGH     | CVE-2026-102554 | com.google.guava:guava 27.1-jre                   | com.google.guava/guava: Google Guava: Denial of Service via unthrottled memory allocation during deserialization                                                               | Affected library API is called on attacker-controlled input                    |
| HIGH     | CVE-2026-42583  | io.netty:netty-codec 4.1.107.Final                | netty: io.netty/netty-codec-compression: io.netty/netty-codec: Netty: Denial of Service via excessive memory allocation in LZ4FrameDecoder                                     | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-59901  | io.netty:netty-codec 4.1.107.Final                | io.netty/netty-codec-compression: Netty: Infinite loop in netty-codec-compression (bzip2)                                                                                      | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-33870  | io.netty:netty-codec-http 4.1.107.Final           | io.netty/netty-codec-http: Netty: Request smuggling via incorrect parsing of HTTP/1.1 chunked transfer encoding extension values                                               | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-42584  | io.netty:netty-codec-http 4.1.107.Final           | netty: io.netty/netty-codec-http: Netty: Incorrect HTTP response parsing leads to data confusion                                                                               | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-42587  | io.netty:netty-codec-http 4.1.107.Final           | netty: io.netty/netty-codec-http: io.netty/netty-codec-http2: Netty: Denial of Service via unbounded memory allocation in HTTP content decompression                           | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-55831  | io.netty:netty-codec-http 4.1.107.Final           | io.netty/netty-codec-http: Netty: Denial of Service via SPDY SETTINGS frame processing                                                                                         | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-55833  | io.netty:netty-codec-http 4.1.107.Final           | netty: io.netty/netty-codec-http: Netty: Denial of Service via SPDY header decompression amplification                                                                         | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-56745  | io.netty:netty-codec-http 4.1.107.Final           | netty: io.netty/netty-codec-http: Netty: Denial of Service via memory exhaustion in SPDY-to-HTTP codec                                                                         | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2025-55163  | io.netty:netty-codec-http2 4.1.107.Final          | netty: netty-codec-http2: Netty MadeYouReset HTTP/2 DDoS Vulnerability                                                                                                         | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-33871  | io.netty:netty-codec-http2 4.1.107.Final          | netty: Netty: Denial of Service via HTTP/2 CONTINUATION frame flood                                                                                                            | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-42587  | io.netty:netty-codec-http2 4.1.107.Final          | netty: io.netty/netty-codec-http: io.netty/netty-codec-http2: Netty: Denial of Service via unbounded memory allocation in HTTP content decompression                           | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-56819  | io.netty:netty-codec-http2 4.1.107.Final          | io.netty/netty-codec-http2: Netty: Denial of Service via HTTP/2 DATA frame memory leak                                                                                         | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2025-24970  | io.netty:netty-handler 4.1.107.Final              | io.netty:netty-handler: SslHandler doesn't correctly validate packets which can lead to native crash when using native SSLEngine                                               | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-44249  | io.netty:netty-handler 4.1.107.Final              | netty-handler: netty-handler: IPv6 subnet rule bypass due to incorrect masking operation                                                                                       | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-45416  | io.netty:netty-handler 4.1.107.Final              | netty-handler: Netty: Denial of Service due to eager buffer allocation in TLS handshake                                                                                        | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2026-50010  | io.netty:netty-handler 4.1.107.Final              | netty-handler: Netty: Improper trust manager handling leads to hostname verification bypass                                                                                    | Untrusted network data reaches affected Netty handler                          |
| HIGH     | CVE-2021-4104   | log4j:log4j 1.2.17                                | log4j: Remote code execution in Log4j 1.x when application is configured to use JMSAppender                                                                                    | Named Log4j utility/appender is enabled and receives attacker input            |
| HIGH     | CVE-2022-23302  | log4j:log4j 1.2.17                                | log4j: Remote code execution in Log4j 1.x when application is configured to use JMSSink                                                                                        | Named Log4j utility/appender is enabled and receives attacker input            |
| HIGH     | CVE-2023-26464  | log4j:log4j 1.2.17                                | log4j1-socketappender: DoS via hashmap logging                                                                                                                                 | Named Log4j utility/appender is enabled and receives attacker input            |
| HIGH     | CVE-2020-11050  | org.java-websocket:Java-WebSocket 1.4.0           | java-websocket: WebSocketClient does not perform SSL hostname validation                                                                                                       | Client connects to an attacker-controlled TLS endpoint through WebSocketClient |
