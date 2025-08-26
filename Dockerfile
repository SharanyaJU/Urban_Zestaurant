# ---------- build stage ----------
FROM maven:3.9.9-eclipse-temurin-23 AS builder
WORKDIR /app

# copy only pom first for dependency caching
COPY urbanzestaurant/pom.xml urbanzestaurant/pom.xml
WORKDIR /app/urbanzestaurant
RUN mvn -B dependency:go-offline

# copy full source and build
COPY urbanzestaurant ./ 
RUN mvn -B -DskipTests clean package

# ---------- runtime stage ----------
FROM eclipse-temurin:23-jdk-jammy
WORKDIR /app

# copy built jar from builder
COPY --from=builder /app/urbanzestaurant/target/*.jar app.jar

# Render expects apps to listen on PORT env var (default 10000)
EXPOSE 10000
ENV PORT=10000

ENTRYPOINT ["sh","-c","java -Dserver.port=${PORT} -Dserver.address=0.0.0.0 -jar /app/app.jar"]
