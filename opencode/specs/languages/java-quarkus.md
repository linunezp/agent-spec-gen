# Java Quarkus Language Profile

> **Para agentes AI:** Este perfil define las convenciones, herramientas y estructura canonica para proyectos Java con Quarkus. Cargar junto con `functional-spec.md` y `technical-spec.md`.

---

## Regla Fundamental: UUID para Frontend, PK para Relaciones Internas

> **OBLIGATORIO.** El backend expone UUID y jamas PK numericas. Ver `../databases/postgresql.md`, `../databases/sql-server.md`, `../databases/mongodb.md`.

```java
// CORRECTO - JAX-RS path usa UUID
@GET
@Path("/{uuid}")
public Uni<UserResponse> getByUuid(@PathParam("uuid") UUID uuid) { ... }

// INCORRECTO
@GET
@Path("/{id}")
public Uni<UserResponse> getById(@PathParam("id") Long id) { ... }  // ❌
```

- API paths: `/users/{uuid}`, nunca `/users/{id}`
- Las entidades Panache tienen `id` (BIGINT, PK) para relaciones internas y `uuid` (UUID, UNIQUE) para exposicion publica
- Los mappers (MapStruct) siempre mapean `uuid → uuid`, nunca exponen `id`

---

## Stack Base

| Componente | Default | Alternativas |
|---|---|---|
| **Runtime** | Java 21 LTS + GraalVM | 17 LTS |
| **Build Tool** | `Maven` (pom.xml) | `Gradle` |
| **Framework** | Quarkus 3.x | - |
| **Reactive** | `Mutiny` (default) | `Reactor`, `RxJava` |
| **Lint** | `checkstyle` + `spotbugs` | - |
| **Format** | `spotless` (Google Java Format) | - |
| **Test** | `JUnit 5` + `RestAssured` | - |
| **Integration Test** | `@QuarkusIntegrationTest` + `Testcontainers` | - |
| **Native Build** | `quarkus-mandrel` / `graalvm` | - |

---

## Estructura Canonica

```
project/
├── src/
│   ├── main/
│   │   ├── java/com/empresa/project/
│   │   │   ├── controller/
│   │   │   │   ├── UserController.java       # @Path, JAX-RS
│   │   │   │   └── HealthController.java     # @Health
│   │   │   ├── service/
│   │   │   │   ├── UserService.java
│   │   │   │   └── impl/
│   │   │   │       └── UserServiceImpl.java  # @ApplicationScoped
│   │   │   ├── repository/
│   │   │   │   └── UserRepository.java       # PanacheRepository
│   │   │   ├── entity/                       # PanacheEntity
│   │   │   │   └── User.java
│   │   │   ├── dto/
│   │   │   │   ├── request/
│   │   │   │   │   └── UserCreateRequest.java
│   │   │   │   └── response/
│   │   │   │       └── UserResponse.java
│   │   │   ├── mapper/
│   │   │   │   └── UserMapper.java           # MapStruct
│   │   │   └── exception/
│   │   │       ├── ExceptionMapper.java      # JAX-RS ExceptionMapper
│   │   │       └── ErrorResponse.java
│   │   └── resources/
│   │       ├── application.properties
│   │       ├── db/migration/                 # Flyway
│   │       └── META-INF/resources/
│   └── test/
│       └── java/com/empresa/project/
│           ├── controller/
│           │   └── UserControllerTest.java
│           ├── service/
│           │   └── UserServiceImplTest.java
│           └── UserControllerIT.java         # Integration test
├── pom.xml
├── Dockerfile.jvm
├── Dockerfile.native
└── docker-compose.yml
```

---

## Modelos, DTOs y Mapper

### Entidad Panache

```java
@Entity
@Table(name = "users")
public class User extends PanacheEntityBase {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    public UUID id;

    @Column(nullable = false, unique = true)
    public String email;

    @Column(nullable = false)
    public String name;

    @Column(nullable = false)
    public String password;  // BCrypt

    @Column(nullable = false)
    @Enumerated(EnumType.STRING)
    public UserStatus status;

    @Column(name = "created_at", nullable = false, updatable = false)
    public LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    public LocalDateTime updatedAt;

    @PrePersist
    void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    // Panache active record pattern (opcional)
    public static PanacheQuery<User> findByStatus(UserStatus status) {
        return find("status", status);
    }

    public static Optional<User> findByEmail(String email) {
        return find("email", email).firstResultOptional();
    }
}
```

### DTOs (Java Records — Quarkus-friendly)

```java
public record UserCreateRequest(
    @NotBlank @Email String email,
    @NotBlank @Size(min = 1, max = 255) String name,
    @NotBlank @Size(min = 8) String password
) {}

public record UserResponse(
    UUID id,
    String email,
    String name,
    UserStatus status,
    LocalDateTime createdAt,
    LocalDateTime updatedAt
) {}

public record PagedResponse<T>(
    List<T> data,
    int page,
    int limit,
    long total,
    int totalPages
) {}
```

### Mapper (MapStruct)

```java
@Mapper(componentModel = "jakarta")
public interface UserMapper {

    UserMapper INSTANCE = Mappers.getMapper(UserMapper.class);

    @Mapping(target = "password", ignore = true)
    UserResponse toResponse(User user);

    List<UserResponse> toResponseList(List<User> users);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "password", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    @Mapping(target = "status", constant = "ACTIVE")
    User toEntity(UserCreateRequest request);
}
```

---

## Repository (PanacheRepository)

```java
@ApplicationScoped
public class UserRepository implements PanacheRepository<User> {

    public Optional<User> findByEmail(String email) {
        return find("email", email).firstResultOptional();
    }

    public Page<User> findByStatus(UserStatus status, Page page) {
        return find("status", status).page(page);
    }

    public long countByStatus(UserStatus status) {
        return count("status", status);
    }
}
```

---

## Controller JAX-RS (Reactive con Mutiny)

```java
@Path("/api/v1/users")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @GET
    @RolesAllowed("ADMIN")
    public Uni<PagedResponse<UserResponse>> list(
        @QueryParam("page") @DefaultValue("1") int page,
        @QueryParam("limit") @DefaultValue("20") int limit,
        @QueryParam("status") UserStatus status
    ) {
        return userService.list(status, Page.of(page - 1, limit));
    }

    @GET
    @Path("/{id}")
    public Uni<UserResponse> getById(@PathParam("id") UUID id) {
        return userService.findById(id);
    }

    @POST
    @ResponseStatus(201)
    public Uni<UserResponse> create(@Valid UserCreateRequest request) {
        return userService.create(request);
    }

    @PUT
    @Path("/{id}")
    public Uni<UserResponse> update(
        @PathParam("id") UUID id,
        @Valid UserUpdateRequest request
    ) {
        return userService.update(id, request);
    }

    @DELETE
    @Path("/{id}")
    @ResponseStatus(204)
    public Uni<Void> delete(@PathParam("id") UUID id) {
        return userService.delete(id);
    }
}
```

---

## Librerias por Dominio (Extensiones Quarkus)

| Dominio | Extension | Alternativa |
|---|---|---|
| **REST** | `quarkus-resteasy-reactive` + `quarkus-resteasy-reactive-jackson` | `quarkus-resteasy` (clasico) |
| **JPA** | `quarkus-hibernate-orm-panache` | `quarkus-hibernate-reactive-panache` |
| **Validation** | `quarkus-hibernate-validator` | - |
| **DB Driver** | `quarkus-jdbc-postgresql` | `quarkus-jdbc-mysql` |
| **Migraciones** | `quarkus-flyway` | `quarkus-liquibase` |
| **Mapper** | `mapstruct` + `quarkus-mapstruct` | - |
| **OpenAPI** | `quarkus-smallrye-openapi` | - |
| **Swagger UI** | `quarkus-smallrye-openapi` (incluye Swagger UI) | - |
| **Auth** | `quarkus-elytron-security-jdbc` | `quarkus-oidc` |
| **JWT** | `quarkus-smallrye-jwt` | - |
| **Cache** | `quarkus-cache` (Caffeine) | `quarkus-redis-cache` |
| **Reactive** | `quarkus-mutiny` | - |
| **Health** | `quarkus-smallrye-health` | - |
| **Metrics** | `quarkus-micrometer-registry-prometheus` | - |
| **Testing** | `quarkus-junit5-mockito` + `quarkus-test-h2` | - |
| **Testcontainers** | `quarkus-testcontainers` | - |
| **Logging** | `quarkus-logging-json` (JSON structured) | - |
| **Native** | `quarkus-mandrel` (GraalVM native) | - |

---

## Comandos

```bash
# Dev mode (hot reload)
./mvnw quarkus:dev

# Test
./mvnw test
./mvnw verify                  # test + integration test

# Format
./mvnw spotless:check
./mvnw spotless:apply

# Lint
./mvnw checkstyle:check

# Build
./mvnw clean package           # JVM jar
./mvnw clean package -Pnative  # native binary

# Docker build
docker build -f src/main/docker/Dockerfile.jvm -t app .
docker build -f src/main/docker/Dockerfile.native -t app-native .
```

---

## Dockerfile

### JVM
```dockerfile
FROM registry.access.redhat.com/ubi8/openjdk-21:1.18
COPY target/quarkus-app/lib/ /deployments/lib/
COPY target/quarkus-app/*.jar /deployments/
COPY target/quarkus-app/app/ /deployments/app/
COPY target/quarkus-app/quarkus/ /deployments/quarkus/
EXPOSE 8080
USER 185
ENV JAVA_OPTS_APPEND="-Dquarkus.http.host=0.0.0.0 -Djava.util.logging.manager=org.jboss.logmanager.LogManager"
ENTRYPOINT ["java", "-jar", "/deployments/quarkus-run.jar"]
```

### Native
```dockerfile
FROM quay.io/quarkus/quarkus-micro-image:2.0
COPY target/*-runner /application
EXPOSE 8080
USER 1001
CMD ["./application", "-Dquarkus.http.host=0.0.0.0"]
```

---

## Checklist de Calidad

- [ ] `mvn test` 100% pass
- [ ] `mvn checkstyle:check` sin errores
- [ ] `mvn spotbugs:check` sin High/Critical
- [ ] Cobertura > 80% (`mvn verify` con jacoco)
- [ ] `@Valid` en endpoints REST
- [ ] Mappers con MapStruct (`componentModel = "jakarta"`)
- [ ] `application.properties` sin secretos
- [ ] OpenAPI en `/q/swagger-ui`
- [ ] Health en `/q/health`
- [ ] `quarkus.http.cors.origins` configurado (no wildcard en prod)
