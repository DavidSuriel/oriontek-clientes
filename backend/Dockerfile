FROM maven:3.9-eclipse-temurin-21 AS construccion
WORKDIR /app

# El pom va primero para no descargar las dependencias cada vez que cambia el código.
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

COPY src ./src
RUN mvn -B -q package -DskipTests

FROM eclipse-temurin:21-jre
WORKDIR /app

RUN useradd --system --no-create-home clientes
COPY --from=construccion /app/target/*.jar app.jar
USER clientes

# Con 512 MB, la mitad es para el heap; Java necesita el resto para clases, hilos y buffers.
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=50 -XX:+UseSerialGC"

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
