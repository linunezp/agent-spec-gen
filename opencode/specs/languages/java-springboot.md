# Java Spring Boot Language Profile

> **Para agentes AI:** Este perfil define las convenciones, herramientas y estructura canonica para proyectos Java con Spring Boot 3. Cargar junto con `functional-spec.md` y `technical-spec.md`.

---

## Regla Fundamental: UUID para Frontend, PK para Relaciones Internas

> **OBLIGATORIO.** El backend expone UUID y jamas PK numericas. Ver `../databases/postgresql.md`, `../databases/sql-server.md`, `../databases/mongodb.md`.

```java
// CORRECTO - DTOs exponen UUID
public record UserResponse(
    UUID uuid,              // Identificador publico
    String email,
    String name
) {}

// CORRECTO - Controller usa UUID en path
@GetMapping("/{uuid}")
public UserResponse getByUuid(@PathVariable UUID uuid) { ... }

// INCORRECTO - Jamas exponer id (PK BIGINT)
@GetMapping("/{id}")
public UserResponse getById(@PathVariable Long id) { ... }  // ❌
```

- API paths: `/users/{uuid}`, nunca `/users/{id}`
- Las entidades JPA tienen `id` (BIGINT, PK) para relaciones internas y `uuid` (UUID, UNIQUE) para exposicion publica
- Los mappers (MapStruct) siempre mapean `uuid → uuid`, nunca exponen `id`

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Runtime** | Java 21 LTS | 17 LTS |
| **Build Tool** | `Maven` (pom.xml) | `Gradle` (build.gradle) |
| **Framework** | Spring Boot 3.4+ | - |
| **Lint** | `checkstyle` + `spotbugs` | `sonarlint`, `pmd` |
| **Format** | `spotless` (Google Java Format) | `prettier-java` |
| **Test** | `JUnit 5` + `Mockito` | `TestNG` |
| **Integration Test** | `Spring Boot Test` + `Testcontainers` | - |
| **Code Gen** | `Lombok` + `MapStruct` | `records` (Java 17+) |

---

## Estructura Canonica

```
project/
├── src/
│   ├── main/
│   │   ├── java/com/empresa/project/
│   │   │   ├── ProjectApplication.java       # @SpringBootApplication
│   │   │   ├── config/
│   │   │   │   ├── SecurityConfig.java       # SecurityFilterChain
│   │   │   │   ├── CorsConfig.java
│   │   │   │   └── OpenApiConfig.java        # springdoc-openapi
│   │   │   ├── controller/
│   │   │   │   ├── UserController.java       # @RestController
│   │   │   │   └── AuthController.java
│   │   │   ├── service/
│   │   │   │   ├── UserService.java          # Interfaz
│   │   │   │   └── impl/
│   │   │   │       └── UserServiceImpl.java  # @Service
│   │   │   ├── repository/
│   │   │   │   └── UserRepository.java       # extends JpaRepository
│   │   │   ├── model/                        # Entidades JPA
│   │   │   │   ├── User.java                 # @Entity
│   │   │   │   └── BaseEntity.java           # @MappedSuperclass
│   │   │   ├── dto/                          # Data Transfer Objects
│   │   │   │   ├── request/
│   │   │   │   │   ├── UserCreateRequest.java
│   │   │   │   │   └── UserUpdateRequest.java
│   │   │   │   └── response/
│   │   │   │       ├── UserResponse.java
│   │   │   │       └── UserListResponse.java
│   │   │   ├── mapper/                       # MapStruct
│   │   │   │   └── UserMapper.java
│   │   │   ├── exception/
│   │   │   │   ├── GlobalExceptionHandler.java  # @ControllerAdvice
│   │   │   │   ├── ResourceNotFoundException.java
│   │   │   │   └── ErrorResponse.java
│   │   │   └── security/
│   │   │       ├── JwtProvider.java
│   │   │       └── JwtAuthFilter.java
│   │   └── resources/
│   │       ├── application.yml
│   │       ├── application-dev.yml
│   │       ├── application-prod.yml
│   │       └── db/migration/                 # Flyway
│   │           └── V1__init_schema.sql
│   └── test/
│       └── java/com/empresa/project/
│           ├── controller/
│           │   └── UserControllerTest.java
│           ├── service/
│           │   └── UserServiceImplTest.java
│           └── repository/
│               └── UserRepositoryTest.java
├── pom.xml
├── Dockerfile
└── docker-compose.yml
```

---

## Modelos, DTOs y Mapper (MapStruct)

### Entidad JPA (Model)

```java
@Entity
@Table(name = "users")
@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class User extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false, unique = true, length = 255)
    private String email;

    @Column(nullable = false, length = 255)
    private String name;

    @Column(nullable = false)
    private String password;  // BCrypt hashed

    @Column(nullable = false)
    @Enumerated(EnumType.STRING)
    private UserStatus status;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
```

### DTO Request

```java
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserCreateRequest {

    @NotBlank(message = "Email es obligatorio")
    @Email(message = "Formato de email invalido")
    private String email;

    @NotBlank(message = "Nombre es obligatorio")
    @Size(min = 1, max = 255)
    private String name;

    @NotBlank(message = "Password es obligatorio")
    @Size(min = 8, message = "Password debe tener al menos 8 caracteres")
    private String password;
}
```

### DTO Response

```java
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserResponse {
    private UUID id;
    private String email;
    private String name;
    private UserStatus status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PagedResponse<T> {
    private List<T> data;
    private int page;
    private int limit;
    private long total;
    private int totalPages;
}
```

### Mapper (MapStruct)

```java
@Mapper(componentModel = "spring")
public interface UserMapper {

    UserMapper INSTANCE = Mappers.getMapper(UserMapper.class);

    User toEntity(UserCreateRequest request);

    @Mapping(target = "password", ignore = true)
    UserResponse toResponse(User user);

    List<UserResponse> toResponseList(List<User> users);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "password", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    void updateEntity(UserUpdateRequest request, @MappingTarget User user);
}
```

---

## Spring Boot Data (JPA Repository)

```java
@Repository
public interface UserRepository extends JpaRepository<User, UUID>, JpaSpecificationExecutor<User> {

    Optional<User> findByEmail(String email);

    boolean existsByEmail(String email);

    @Query("SELECT u FROM User u WHERE u.status = :status")
    Page<User> findByStatus(@Param("status") UserStatus status, Pageable pageable);

    @Modifying
    @Query("UPDATE User u SET u.status = :status WHERE u.id = :id")
    int updateStatus(@Param("id") UUID id, @Param("status") UserStatus status);
}
```

### Especificaciones Dinamicas

```java
public class UserSpecification {

    public static Specification<User> hasStatus(UserStatus status) {
        return (root, query, cb) ->
            status == null ? null : cb.equal(root.get("status"), status);
    }

    public static Specification<User> nameContains(String name) {
        return (root, query, cb) ->
            StringUtils.isBlank(name) ? null :
                cb.like(cb.lower(root.get("name")), "%" + name.toLowerCase() + "%");
    }
}
```

---

## Librerias por Dominio

| Dominio | Recomendado | Alternativa |
|---|---|---|
| **Web** | `spring-boot-starter-web` | `spring-boot-starter-webflux` |
| **JPA/Data** | `spring-boot-starter-data-jpa` + Hibernate | `jOOQ`, `MyBatis` |
| **Validation** | `spring-boot-starter-validation` (Bean Validation) | - |
| **DB Driver** | `postgresql` / `mysql-connector-j` | `h2` (test) |
| **Migraciones** | `flyway-core` + `flyway-database-postgresql` | `liquibase` |
| **Mapper** | `mapstruct` + `mapstruct-processor` | `modelmapper` |
| **Boilerplate** | `lombok` | Java 17+ `records` |
| **OpenAPI** | `springdoc-openapi-starter-webmvc-ui` | - |
| **Auth** | `spring-boot-starter-security` + `jjwt` | `spring-security-oauth2` |
| **Cache** | `spring-boot-starter-cache` + `caffeine` | `redis` |
| **Testing** | `spring-boot-starter-test` + `testcontainers` | - |
| **Test DB** | `testcontainers:postgresql` / `h2` | - |
| **Logging** | `logback` (default Spring Boot) | `log4j2` |

---

## Comandos

```bash
# Maven
mvn clean compile
mvn spring-boot:run -Dspring-boot.run.profiles=dev
mvn test
mvn test -Dtest=UserServiceTest
mvn verify                          # test + integration test
mvn spotless:check                  # format check
mvn spotless:apply                  # format apply
mvn checkstyle:check                # lint
mvn spotbugs:check                  # static analysis
mvn clean package -DskipTests       # build jar
java -jar target/project-0.0.1.jar  # run jar

# Gradle (alternativo)
./gradlew build
./gradlew test
./gradlew spotlessCheck
./gradlew bootRun
```

---

## Dockerfile Base

```dockerfile
FROM eclipse-temurin:21-jdk-alpine AS builder
WORKDIR /app
COPY pom.xml ./
COPY src ./src
RUN ./mvnw clean package -DskipTests

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY --from=builder /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

---

## Checklist de Calidad

- [ ] `mvn test` 100% pass
- [ ] `mvn checkstyle:check` sin errores
- [ ] `mvn spotbugs:check` sin High/Critical
- [ ] Cobertura > 80% (`mvn verify` con jacoco)
- [ ] DTOs con `@Valid` en controllers
- [ ] Mappers con MapStruct (`componentModel = "spring"`)
- [ ] Entidades con `@PrePersist` / `@PreUpdate` para timestamps
- [ ] `application.yml` sin secretos (usar variables de entorno)
- [ ] OpenAPI en `/swagger-ui.html` (`springdoc-openapi`)
- [ ] Health check en `/actuator/health`
