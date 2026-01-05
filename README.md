# Proyecto de Automatización - Serenity BDD + Karate Framework

## Descripción

Proyecto de automatización de pruebas que combina Serenity BDD para pruebas de interfaz web y Karate Framework para pruebas de API REST. El proyecto implementa un flujo integrado donde las pruebas de UI generan datos dinámicos que son consumidos por las pruebas de API.

## Stack Tecnológico

**Pruebas UI - Serenity BDD:**
- Java 17
- Serenity BDD 4.2.9
- Selenium WebDriver
- Cucumber (Gherkin)
- JUnit
- Maven

**Pruebas API - Karate Framework:**
- Karate 1.4.1
- JUnit 5
- Maven

**Características:**
- Generación dinámica de usuarios únicos en cada ejecución (timestamp-based)
- Integración entre UI y API mediante archivos JSON compartidos
- Patrón Page Object Model (POM)
- Reportes HTML con capturas de pantalla

## Requisitos Previos

- Java 17 o superior
- Maven 3.6+
- ChromeDriver Versión 143.0.7499.170

## Estructura del Proyecto

```
automation-encora-bl-serenity-karate/
├── serenity-web-modules/          # Módulo de pruebas UI
│   ├── src/test/java/
│   │   └── com/parabank/pe/
│   │       ├── definitions/       # Step Definitions
│   │       ├── pages/            # Page Objects
│   │       ├── steps/            # Step implementations
│   │       └── utilities/        # UserNameGenerator, CredentialsStorage
│   └── pom.xml
│
├── karate-api-module/             # Módulo de pruebas API
│   ├── src/test/java/tests/features/
│   │   ├── parabank-tests.feature
│   │   └── parabank-e2e.feature
│   └── pom.xml
│
├── test-data/
│   └── credentials.json           # Datos compartidos entre módulos
│
└── pom.xml                        # POM padre
```

## Ejecución de Pruebas

### Ejecutar solo pruebas de Serenity (UI)

```bash
cd serenity-web-modules
mvn clean verify
```

Reporte generado en: `serenity-web-modules/target/site/serenity/index.html`

### Ejecutar solo pruebas de Karate (API)

```bash
cd karate-api-module
mvn clean test
```

Reporte generado en: `karate-api-module/target/karate-reports/karate-summary.html`

### Ejecutar ambos proyectos (Serenity + Karate)

Desde el directorio raíz:

```bash
mvn clean verify
```

Este comando ejecutará:
1. Pruebas de Serenity (UI) - genera usuarios dinámicos
2. Pruebas de Karate (API) - consume datos generados

### Ejecutar tests específicos por tags (Karate)

```bash
cd karate-api-module
mvn test -Dkarate.options="--tags @smoke"
```

Tags disponibles: `@smoke`, `@e2e`, `@integration`

## Integración Serenity + Karate

El proyecto implementa un mecanismo de integración donde:

1. Serenity ejecuta registro de usuario en UI
2. Guarda credenciales en `test-data/credentials.json`
3. Karate lee el JSON y ejecuta pruebas de API con esos datos

Formato del JSON generado:
```json
{
    "username": "Bluna_Test_01051430",
    "password": "1234567890",
    "timestamp": 1735998000000
}
```

## Casos de Prueba

**API Tests (Karate):**

| Test | Endpoint | Validaciones |
|------|----------|--------------|
| Test 1 | POST /createAccount | Status 200, accountId, tipo, balance |
| Test 2 | GET /accounts/{accountID} | Account asociada al cliente |
| Test 3 | POST /transfer | Transferencia exitosa |
| Test 4 | GET /transactions/{accountId} | Transacciones registradas correctamente |

**UI Tests (Serenity):**
- Registro de usuario con datos válidos
- Login con credenciales generadas dinámicamente

## Reportes

**Serenity:**
- HTML report con screenshots por cada paso
- Ubicación: `serenity-web-modules/target/site/serenity/index.html`

**Karate:**
- HTML summary con request/response detallados
- Ubicación: `karate-api-module/target/karate-reports/karate-summary.html`

## Notas Técnicas

- Los usernames se generan con formato `Bluna_Test_MMddHHmm` basado en timestamp
- Las credenciales persisten en `test-data/credentials.json` para reutilización
- ChromeDriver debe coincidir con la versión de Chrome instalada https://googlechromelabs.github.io/chrome-for-testing/known-good-versions-with-downloads.json
- Los tests pueden ejecutarse en ambientes sin interfaz gráfica configurando headless mode

## Autor

Brandon Luna

## Licencia

Proyecto de uso educativo y pruebas técnicas







