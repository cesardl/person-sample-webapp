# Build the WAR on the host first (mvn clean package) — this image only
# runs it, it doesn't build it, so it stays thin and doesn't need Maven,
# the JDK, or your M2 repo baked in.
# Keep the Tomcat version in sync with <tomcat.version> in pom.xml
# (tomcat-dbcp is provided by this image).
FROM tomcat:11.0.30-jre21

RUN rm -rf /usr/local/tomcat/webapps/*
# Filename becomes the context path on Tomcat's auto-deploy, matching the
# /TrainingSpringMVC path already used by the local SmartTomcat run config
# (.idea/workspace.xml).
COPY target/person-sample-webapp.war /usr/local/tomcat/webapps/TrainingSpringMVC.war

# Overrides jdbc.properties: Spring's PropertySourcesPlaceholderConfigurer
# resolves placeholders against the environment before the properties file,
# so this env var wins over the baked-in jdbc.url without touching the WAR.
# host.docker.internal is the computer running Docker Desktop, where mysql-v9
# is published on 3314. Override with `docker run -e JDBC_URL=...` as needed.
ENV JDBC_URL=jdbc:mysql://host.docker.internal:3314/crud?sslMode=REQUIRED&zeroDateTimeBehavior=convertToNull

EXPOSE 8080
# .env holds JDBC_PASSWORD (copy .env.example). Published on this computer
# only: other devices use https://person.lab.cesardl.dev, through Nginx.
# No --restart policy: this is started on demand, not meant to come back
# on its own after a Docker/host restart.
#   docker build -t person-sample-webapp:1.1.0 -t person-sample-webapp:latest .
#   docker run -d --name person-sample-webapp --env-file .env \
#     -p 127.0.0.1:8284:8080 person-sample-webapp:1.1.0
