# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

A small Spring MVC + Hibernate CRUD sample app for managing `Person` records (name, gender, date of birth). It originated from a 2009 Netbeans/Glassfish tutorial ("Simple CRUD - SpringMVC & Hibernate3") and has been incrementally upgraded in place since (Spring 3.2 → 7.1, Hibernate 3 → 7.4, Java 8 → 21, mysql-connector 5 → 26.x — see git log). There is no business logic beyond basic CRUD; treat this as a reference/training app, not a product.

Stack: Spring Framework 7.1 (plain framework, imported via `spring-framework-bom` — **no Spring Boot**; the enforcer bans `org.springframework.boot`), Hibernate ORM 7.4, Jakarta EE 11 (Servlet 6.1, JSTL 3.0), Tomcat 11, MySQL 9, SLF4J 2 → reload4j, JUnit Jupiter 6 + AssertJ + `MockMvcTester`.

## Build, test, run

JDK 21 and Maven 3.9+ are required, enforced by `maven-enforcer-plugin` (`requireJavaVersion [21,)`, `requireMavenVersion [3.9.0,)`, plus `bannedDependencies` and `dependencyConvergence`). JDK 21 is **not** the default JDK on this machine — the environment's `JAVA_HOME` points at JDK 11. Point Maven at a JDK 21 install (e.g. `C:\Program Files\Java\jdk-21`) before building. The local Maven repo is a custom `E:\M2_REPO` configured in the global `settings.xml`; don't override it.

- Build + full verify: `mvn clean verify` (use `clean` after dependency changes — stale classes can hide API removals)
- Run all tests: `mvn test`. They need `JDBC_PASSWORD` in the environment; `README.md` has the line that loads it from `.env`.
- Run a single test method: `mvn test -Dtest=PersonControllersTest#indexTest`
- Package the WAR: `mvn clean package` → `target/person-sample-webapp.war`
- JaCoCo coverage runs during `verify` (bound to `prepare-package`); report lands in `target/site/jacoco/`.
- The compiler runs with `-Xlint:unchecked -Xlint:deprecation`; keep the build free of deprecation warnings.
- `mvn dependency:analyze` reports several "unused declared" dependencies that are false positives — they're used only from the XML contexts, `web.xml`, JSPs or at runtime (`spring-webmvc`, `spring-tx`, `spring-orm`, `tomcat-dbcp`, JSTL, `slf4j-reload4j`, `mysql-connector-j`, `junit-jupiter-engine`). Don't remove them.

### Database (test prerequisite)

There is no in-memory DB and no mocking of Hibernate/Spring — `PersonControllersTest` boots the real `applicationContext.xml` + `dispatcher-servlet.xml` and talks to an actual MySQL instance. Before building or testing:

1. Load `database/ddl_dml.sql` into MySQL — it drops/recreates the `crud` database, creates `tbl_person`, and inserts sample rows.
2. Make sure MySQL is reachable at the coordinates in `src/main/webapp/WEB-INF/jdbc.properties` (`jdbc:mysql://localhost:3314/crud`, user `person`) — here that's the `mysql-v9` Docker container (`mysql:9.7.4.1`) published on 3314, which other projects share.
3. As root, create the app's own account, `person`, with the two statements in the header of `ddl_dml.sql`. It has rights on `crud` only, and `REQUIRE SSL` makes the server refuse it without encryption (the JDBC URLs use `sslMode=REQUIRED`).
4. Put its password in `.env` as `JDBC_PASSWORD` (copy `.env.example`; git ignores `.env`). Never write it in a committed file.

### Running the app

Packaged as a WAR with no embedded server. Two ways to run it:

- **Docker** (`Dockerfile`, `tomcat:11.0.x-jre21` base): build the WAR, then `docker build -t person-sample-webapp:<version> -t person-sample-webapp:latest .` and run the versioned tag with `--env-file .env -p 127.0.0.1:8284:8080` (no `--restart` policy — it's started on demand). The image sets `JDBC_URL` to `host.docker.internal:3314`, which overrides `jdbc.url` from `jdbc.properties` (Spring resolves placeholders against environment variables first). App URL: `https://person.lab.cesardl.dev` from any device on the Tailscale network, or `http://localhost:8284/TrainingSpringMVC/index.html` on this computer only. HTTPS is handled by the Nginx gateway in `D:\Development\Workspace\Servers\https-gateway`; if the port changes, change it in its `nginx/apps.conf` too.
- **IntelliJ SmartTomcat** (config under `.smarttomcat/person/`), serving on port 8282, against a local Tomcat 11. Its run configuration needs the `JDBC_PASSWORD` environment variable.

## Architecture

Classic Spring MVC + Hibernate 3-tier CRUD, wired almost entirely through XML (no `@Configuration`, no Spring Boot):

- `web.xml` (Servlet 6.1 schema) loads `applicationContext.xml` as the **root** context (datasource, Hibernate `SessionFactory`, transaction manager, service/DAO beans) via `ContextLoaderListener`, and maps `DispatcherServlet` to `*.html`. The dispatcher loads `dispatcher-servlet.xml` for the view resolver and per-URL controller beans. XML schema locations are unversioned (`spring-beans.xsd`).
- **DataSource**: `org.apache.tomcat.dbcp.dbcp2.BasicDataSource`. `tomcat-dbcp` is `provided` — Tomcat 11 ships it in `lib/`.
- **Controllers** (`controller/`): one class per URL, each a plain `@Controller` with a `@GetMapping`/`@PostMapping` method (e.g. `ViewPersonController#handleRequest` is `@GetMapping("view.html")`), still wired via explicit `<bean>` declarations in `dispatcher-servlet.xml` (there's no `<context:component-scan>`). `@RequestParam` names are given explicitly (e.g. `@RequestParam("personId")`) since the compiler isn't built with `-parameters`. Routing is handled entirely by `<mvc:annotation-driven/>`'s `RequestMappingHandlerMapping`. The `<mvc:*>` XML namespace is **deprecated as of Spring 7.1** (one `MvcNamespaceHandler` WARN at startup); it's kept deliberately — migrating means moving the MVC config to Java `@EnableWebMvc`.
- **Service layer** (`service/`): `PersonService`/`PersonServiceImpl`. Transaction boundaries are declared in `applicationContext.xml` via `TransactionProxyFactoryBean` (read-only for `get*`, required for everything else) — not via `@Transactional`. `PersonService` keeps its interface because this proxy is a JDK dynamic proxy and needs one.
- **DAO layer** (`dao/`): `PersonDAOHib` talks to Hibernate directly through an injected `SessionFactory`, using the JPA-style `Session` API (`find`, `merge`, `remove`, `createSelectionQuery`) — the Hibernate-native `get`/`saveOrUpdate`/`delete` are deprecated or removed in Hibernate 7. `merge()` returns a separate managed instance, so `savePerson` copies the generated id back onto the caller's object.
- **Model** (`model/Person.java`): the single JPA entity, mapped to `tbl_person` and discovered via Hibernate `packagesToScan` (no `hibernate.cfg.xml`; the MySQL dialect is auto-detected). It is never bound from a request: `SavePersonController` binds `controller/PersonForm` (id, name, gender, and the date posted as `dob` in `dd-MM-yyyy` via `setDob(String)`) and maps it with `toPerson()` — Sonar `java:S4684`, mass assignment.
- **Views**: JSPs under `src/main/webapp/WEB-INF/jsp/`, resolved by `InternalResourceViewResolver`. `index.jsp` paginates with `PersonPage` (a small in-memory pager that replaced Spring's `PagedListHolder`, deprecated for removal since 7.0.3); `IndexController` rebuilds it from the DB on every request and keeps only the current page number in the HTTP session.

## Logging

SLF4J 2 bound to reload4j (the maintained Log4j 1.2 fork), configured by `src/main/resources/log4j.properties`. Spring (via commons-logging 1.3) and Hibernate (via jboss-logging) both end up there. Root logger is `DEBUG`; `org.hibernate`, `org.springframework.orm.jpa.hibernate` and `org.springframework.jndi` are raised to `INFO` (the JNDI one hides expected `NameNotFoundException` probes during placeholder resolution).

## Versions to keep aligned

- `<tomcat.version>` in `pom.xml` (for `tomcat-dbcp`) ↔ the `FROM tomcat:<version>-jre21` tag in `Dockerfile`.
- Spring Framework 7.x `spring-test` needs JUnit Jupiter 6.x (managed via `junit-bom`).
- Spring 7.1 targets Hibernate ORM 7.4 (7.1–7.3 still run; Spring 7's `SpringSessionContext` needs ≥ 7.2).
- `jboss-logging` and `jakarta.xml.bind-api` are pinned in `<dependencyManagement>` only to satisfy `dependencyConvergence` (Hibernate pulls two versions of each) — re-check them when bumping Hibernate.
- Project version in `pom.xml` ↔ the Docker image tag (Sonar takes the version from the pom).
- MySQL in CI (`mysql:9.7.4.1` service on port 3314 in `.github/workflows/build.yml`) ↔ the local `mysql-v9` container and the port in `jdbc.properties`.

## CI / analysis

`.github/workflows/build.yml` (GitHub Actions) runs on pushes to `master`, on pull requests and on demand:

- **build** job: starts a `mysql:9.7.4.1` service published on 3314 (so `jdbc.properties` works unchanged), seeds it from `database/ddl_dml.sql`, creates the `person` user with a throwaway password, runs `mvn clean verify` on Temurin 21, then `mvn sonar:sonar` to SonarQube Cloud. The analysis step only runs when the `SONAR_TOKEN` repository secret is available (it isn't for fork or Dependabot PRs).
- **dependency-graph** job (pushes only): `maven-dependency-submission-action` uploads the resolved dependency tree, so Dependabot also covers transitive dependencies — without it, it only sees what `pom.xml` declares directly.

Sonar uses the Maven scanner (`sonar-maven-plugin`, pinned in `pluginManagement`), configured by the `sonar.*` properties in `pom.xml` — organization `cesardl-github`, project key `org.sanmarcux.samples.mysql.person`, host `https://sonarcloud.io`. There is no `sonar-project.properties` (the Maven scanner ignores it). Sources, binaries, surefire reports and `target/site/jacoco/jacoco.xml` coverage are picked up from the build. Locally: `mvn clean verify sonar:sonar -Dsonar.token=...`, adding `-Dsonar.host.url=http://localhost:9000` for a local SonarQube server. SonarQube Cloud's Automatic Analysis must stay off for this project, or CI analysis is rejected.
