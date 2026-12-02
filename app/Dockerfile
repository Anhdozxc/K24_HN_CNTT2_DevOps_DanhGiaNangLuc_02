# Giai đoạn build: có Gradle và JDK 17
FROM gradle:8.10-jdk17 AS build
WORKDIR /src
COPY . .
RUN gradle bootJar --no-daemon

# Giai đoạn chạy: chỉ có JRE 17 và file jar
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /src/build/libs/shoplite.jar shoplite.jar

# Tạo user thường tên shop, không chạy bằng root
RUN addgroup -S shop && adduser -S shop -G shop
USER shop

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "shoplite.jar"]
