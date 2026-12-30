# Person Sample Webapp [![Quality Gate](https://sonarcloud.io/api/project_badges/measure?project=org.sanmarcux.samples.mysql.person&metric=alert_status)](https://sonarcloud.io/dashboard?id=org.sanmarcux.samples.mysql.person) [![Coverage](https://sonarcloud.io/api/project_badges/measure?project=org.sanmarcux.samples.mysql.person&metric=coverage)](https://sonarcloud.io/component_measures?id=org.sanmarcux.samples.mysql.person&metric=coverage)

Is an application that I implement when studiyng about Spring. 
Now I'm using Maven and Tomcat to launch the app.

### Stack

- Spring Framework 7.1 (plain Spring MVC, XML-configured — no Spring Boot), Hibernate ORM 7.4, Jakarta EE 11 (Servlet 6.1, JSP + JSTL 3.0)
- Tomcat 11 (the Tomcat DBCP pool is supplied by the container), MySQL 9 via `mysql-connector-j`
- Logging: SLF4J 2 → reload4j, configured by `src/main/resources/log4j.properties`
- Tests: JUnit Jupiter 6, AssertJ, Spring `MockMvcTester`

### Requirements

- JDK 21 and Maven 3.9+ (enforced by `maven-enforcer-plugin`; the build fails fast otherwise).
- A reachable MySQL 9 instance (`mysql:9.7.4.1`, the version CI uses) seeded from `database/ddl_dml.sql` (drops/recreates the `crud` schema), with the `person` user granted on `crud` (the script's header has the two statements). Its password goes in the `JDBC_PASSWORD` environment variable; keep it in `.env` (copy `.env.example`), which git ignores. `src/main/webapp/WEB-INF/jdbc.properties` points at `localhost:3314`, i.e. a local MySQL 9 container published on that port. The tests boot the real Spring context against this database — there is no in-memory DB.

### Build and test

The tests need `JDBC_PASSWORD`. Load it from `.env` first:

```
set -a; . ./.env; set +a                                                       # Git Bash
$env:JDBC_PASSWORD = (Get-Content .env) -match '^JDBC_PASSWORD=' -replace '^JDBC_PASSWORD='   # PowerShell
```

```
mvn clean verify                                   # enforcer rules, compile, tests, JaCoCo, WAR
mvn test -Dtest=PersonControllersTest#indexTest    # a single test
```

The WAR (`target/person-sample-webapp.war`) deploys to a Tomcat 11 / Servlet 6.1 container (locally via IntelliJ's SmartTomcat plugin, config under `.smarttomcat/`). In IntelliJ, add `JDBC_PASSWORD` to the environment variables of the run configuration.

### CI and code analysis

GitHub Actions (`.github/workflows/build.yml`) runs `mvn clean verify` against a `mysql:9.7.4.1` service container on every push to `master` and every pull request, then `mvn sonar:sonar` to send the analysis (including JaCoCo coverage) to SonarQube Cloud. On pushes to `master` it also submits the full Maven dependency tree, so Dependabot alerts on transitive dependencies too.

The Sonar settings live in `pom.xml` (`sonar.*` properties); there is no `sonar-project.properties`. To analyze from your machine:

```
mvn clean verify sonar:sonar -Dsonar.token=<SonarQube Cloud token>
mvn clean verify sonar:sonar -Dsonar.host.url=http://localhost:9000 -Dsonar.token=<local token>   # local SonarQube server
```

### Docker

The image only runs the WAR, so build it first. It reaches MySQL at `host.docker.internal:3314`, the port published on this computer (override with `-e JDBC_URL=...`), and takes the password from `.env`:

```
mvn clean package
docker build -t person-sample-webapp:1.1.0 -t person-sample-webapp:latest .
docker run -d --name person-sample-webapp --env-file .env -p 127.0.0.1:8284:8080 person-sample-webapp:1.1.0
```

Then open http://localhost:8284/TrainingSpringMVC/index.html on this computer, or https://person.lab.cesardl.dev on any device in the Tailscale network. HTTPS comes from the Nginx gateway, kept outside this repository, which expects the app on port 8284.

See `CLAUDE.md` for the architecture overview.

### From the author

You can find the original sample in this [link](https://henrihnr.wordpress.com/2009/05/25/simple-crud-springmvc-hibernate3/).

Some words of the author 

    "Simple CRUD - SpringMVC & Hibernate" is just simple (there's no complex business rule) and built using SpringMVC and Hibernate3. You're free to use or alter this code for whatever your intentions :)
    
    Requirements:
    - Netbeans 6.5
    - Application Server (e.g. Glassfish2)
    - MySql 5
    
    Steps to run:
    1. extract Simple CRUD - SpringMVC & Hibernate3.zip
    2. open project using netbeans 6.5
    3. resolve missing library by adding below library (available from http://commons.apache.org/)
    -commons-pool.jar
    -commons-dbcp.jar
    ****4. run script at project_folder/docs/ddl_dml.sql
    5. run project..
    6. that's all...
    
    Regards,
    henrihnr