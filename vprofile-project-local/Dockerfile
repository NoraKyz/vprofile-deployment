FROM maven:3.9-amazoncorretto-17-alpine AS builder

WORKDIR /app
ENV MAVEN_OPTS="-Xmx512m"

COPY pom.xml .
RUN mvn dependency:go-offline -B || true
COPY src ./src
RUN mvn clean package -DskipTests -B

FROM amazoncorretto:17-alpine-jdk

ENV CATALINA_HOME=/usr/local/tomcat
ENV PATH=$CATALINA_HOME/bin:$PATH

RUN apk add --no-cache curl tar \
    && mkdir -p "$CATALINA_HOME" \
    && curl -fsSL https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.24/bin/apache-tomcat-10.1.24.tar.gz | tar -xzf - --strip-components=1 -C "$CATALINA_HOME" \
    && rm -rf "$CATALINA_HOME/webapps/"* \
    && chmod +x "$CATALINA_HOME/bin"/*.sh

RUN addgroup -S vprofile && adduser -S -G vprofile vprofile

COPY --from=builder --chown=vprofile:vprofile /app/target/vprofile-v2.war $CATALINA_HOME/webapps/ROOT.war

RUN chown -R vprofile:vprofile $CATALINA_HOME

USER vprofile

EXPOSE 8080
CMD ["catalina.sh", "run"]
