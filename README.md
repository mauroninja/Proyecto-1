# Proyecto 1 – Software con integración continua

**Módulo:** Énfasis Profesional I (Integración Continua) – Politécnico Grancolombiano
**Estado:** Entrega 3 (Semanas 7 y 8) – plataforma integrada con contenedores, Jenkins, Travis CI, Codeship y GitHub Actions

| Entrega | Semana | Contenido | Dónde está |
|---|---|---|---|
| 1 | 3 | Dos contenedores Docker comunicados (Node.js + Nginx) | `Dockerfile`, `Dockerfile.nginx`, `nginx.conf`, `docker-compose.yml` |
| 2 | 5 | Jenkins como gestor de operaciones | `jenkins/`, `docker-compose.jenkins.yml`, `Jenkinsfile`, [ENTREGA2-JENKINS.md](ENTREGA2-JENKINS.md) |
| 3 | 7–8 | Travis CI, Codeship, pruebas automáticas y documento final | `.travis.yml`, `codeship-*.yml`, `test/`, [ENTREGA3-DOCUMENTO-FINAL.md](ENTREGA3-DOCUMENTO-FINAL.md) |

## Arquitectura

```
 Navegador / cliente
        │  http://localhost:8080
        ▼
┌──────────────────┐   red-proyecto   ┌──────────────────┐
│  Contenedor      │ ───────────────► │  Contenedor      │
│  nginx (:80)     │  http://app:3000 │  app Node (:3000)│
└──────────────────┘                  └──────────────────┘

 git push ──► GitHub ──┬──► GitHub Actions (.github/workflows/ci.yml)
                       ├──► Travis CI      (.travis.yml)
                       ├──► Codeship Pro   (codeship-services.yml, codeship-steps.yml)
                       └──► Jenkins local  (Jenkinsfile, Poll SCM o webhook)
```

Todos los servidores de integración continua ejecutan los mismos tres pasos:

1. **Pruebas unitarias** de la API (`npm test`).
2. **Construcción** de los dos contenedores.
3. **Verificación** de que nginx se comunica con la app (`scripts/verificar-comunicacion.sh`).

## Estructura

```
Proyecto-1/
├── app.js                        # API Node.js (Express)
├── package.json                  # Dependencias y scripts (start, test)
├── test/app.test.js              # Pruebas automáticas (node:test)
├── Dockerfile                    # Contenedor 1: app Node.js
├── Dockerfile.nginx              # Contenedor 2: nginx proxy inverso
├── Dockerfile.test               # Imagen para correr las pruebas (Jenkins, Codeship)
├── nginx.conf
├── docker-compose.yml            # Levanta app + nginx en la red red-proyecto
├── scripts/verificar-comunicacion.sh
├── jenkins/                      # Imagen de Jenkins con Docker CLI y plugins
│   ├── Dockerfile
│   └── plugins.txt
├── docker-compose.jenkins.yml    # Levanta Jenkins en http://localhost:8081
├── Jenkinsfile                   # Pipeline de Jenkins
├── .travis.yml                   # Pipeline de Travis CI
├── codeship-services.yml         # Codeship Pro: servicios
├── codeship-steps.yml            # Codeship Pro: pasos
├── .github/workflows/ci.yml      # Pipeline de GitHub Actions
├── ENTREGA2-JENKINS.md
└── ENTREGA3-DOCUMENTO-FINAL.md   # Historial, problemas, responsabilidades y opiniones
```

## Cómo ejecutar

Requisitos: Docker Desktop, Git y (para las pruebas sin Docker) Node.js 20 o superior.

```bash
git clone https://github.com/mauroninja/Proyecto-1.git
cd Proyecto-1
docker compose up --build
```

Abrir **http://localhost:8080** y **http://localhost:8080/health**. Para detener: `docker compose down`.

### Pruebas

```bash
npm install
npm test
```

### Verificar la comunicación entre contenedores

```bash
docker compose up -d --build
sh scripts/verificar-comunicacion.sh
```

| Prueba | Comando | Resultado esperado |
|---|---|---|
| Contenedores corriendo | `docker ps` | Aparecen `app` y `nginx` |
| Red compartida | `docker network ls` | Aparece la red `..._red-proyecto` |
| nginx → app directo | `docker exec nginx wget -qO- http://app:3000/health` | `{"estado":"ok"}` |
| Desde el navegador | http://localhost:8080/health | `{"estado":"ok"}` |

## Endpoints

| Ruta | Descripción |
|---|---|
| `GET /` | Mensaje de saludo, nombre del contenedor y fecha |
| `GET /health` | Estado de la aplicación |

## Integración continua

| Herramienta | Archivo | Cómo activarla |
|---|---|---|
| GitHub Actions | `.github/workflows/ci.yml` | Automática en cada push a `main` (pestaña **Actions**) |
| Jenkins | `Jenkinsfile` | Ver [ENTREGA2-JENKINS.md](ENTREGA2-JENKINS.md) |
| Travis CI | `.travis.yml` | https://app.travis-ci.com → *Sign in with GitHub* → activar `Proyecto-1` |
| Codeship Pro | `codeship-services.yml`, `codeship-steps.yml` | Ver nota en el documento final: CloudBees retiró Codeship el 31 de enero de 2026 |

Detalles, historial de cambios y solución de problemas en [ENTREGA3-DOCUMENTO-FINAL.md](ENTREGA3-DOCUMENTO-FINAL.md).

## Integrantes

| Nombre | Rol |
|---|---|
| Andres Mauricio Torres | Programador |
