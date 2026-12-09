# Entrega 3 – Documento final

**Módulo:** Énfasis Profesional I (Integración Continua) – Politécnico Grancolombiano
**Proyecto:** Proyecto de software basado en herramientas de integración continua
**Repositorio:** https://github.com/mauroninja/Proyecto-1

---

## 1. Resumen

La plataforma es una API Node.js (Express) publicada detrás de un proxy inverso nginx. Cada componente corre en su propio contenedor Docker y ambos se comunican por la red `red-proyecto`. Sobre esa base se integraron cuatro servidores de integración continua que, ante cada cambio en GitHub, ejecutan los mismos pasos:

1. Pruebas unitarias de la API (`npm test`, 3 casos).
2. Construcción de las imágenes `app` y `nginx`.
3. Arranque de los contenedores y verificación de la comunicación nginx → app (`scripts/verificar-comunicacion.sh`).

| Herramienta | Tipo | Configuración | Dónde corre |
|---|---|---|---|
| Docker / Docker Compose | Contenedores | `Dockerfile`, `Dockerfile.nginx`, `docker-compose.yml` | Equipo local y servidores de CI |
| Jenkins | CI autoalojado | `jenkins/`, `docker-compose.jenkins.yml`, `Jenkinsfile` | Contenedor local (http://localhost:8081) |
| Travis CI | CI en la nube | `.travis.yml` | travis-ci.com |
| Codeship Pro | CI en la nube basado en Docker | `codeship-services.yml`, `codeship-steps.yml` | CloudBees (servicio retirado, ver 4.3) |
| GitHub Actions | CI en la nube | `.github/workflows/ci.yml` | GitHub |

---

## 2. Historial de cambios

| Fecha | Entrega | Cambio |
|---|---|---|
| 2026-11-11 | 1 | Creación del repositorio en GitHub (*Initial commit*). |
| 2026-11-11 | 1 | Se suben la app Node.js, `Dockerfile`, `Dockerfile.nginx`, `nginx.conf` y `docker-compose.yml`: dos contenedores comunicados por la red `red-proyecto`. |
| 2026-11-11 | 1 | Se actualizan los integrantes en el README. |
| 2026-11-11 | 1 | Se agrega el flujo *Docker Image CI* de GitHub Actions. |
| 2026-11-25 | 2 | Se suben `Jenkinsfile`, `docker-compose.jenkins.yml`, `plugins.txt`, la imagen de Jenkins y `ENTREGA2-JENKINS.md`. |
| 2026-12-09 | 3 | **Corrección:** la imagen de Jenkins había reemplazado al `Dockerfile` de la app. Se movió a `jenkins/Dockerfile` (con `plugins.txt`) y se restauró el `Dockerfile` de Node.js. |
| 2026-12-09 | 3 | `app.js` exporta la app para poder probarla; se agregan `test/app.test.js` y el script `npm test`. |
| 2026-12-09 | 3 | Se agrega `HEALTHCHECK` al contenedor de la app. |
| 2026-12-09 | 3 | Se agrega `scripts/verificar-comunicacion.sh`, compartido por todos los pipelines. |
| 2026-12-09 | 3 | Jenkins: nueva etapa *Pruebas unitarias* (`Dockerfile.test`). |
| 2026-12-09 | 3 | Se agregan `.travis.yml` (Travis CI) y `codeship-services.yml` / `codeship-steps.yml` (Codeship Pro). |
| 2026-12-09 | 3 | GitHub Actions: el flujo pasa a `ci.yml` con tres trabajos (pruebas, contenedores, imagen de Jenkins). |
| 2026-12-09 | 3 | README y este documento final. |

El historial completo puede consultarse con `git log` o en la pestaña **Commits** del repositorio.

---

## 3. Funcionamiento de cada herramienta

### 3.1 Docker
- `app`: imagen `node:20-alpine`, expone el puerto 3000 solo dentro de la red de Docker.
- `nginx`: imagen `nginx:alpine`, publica el puerto 8080 del equipo y reenvía a `http://app:3000`.
- Docker Compose crea la red `red-proyecto`, donde cada servicio es accesible por su nombre.

### 3.2 Jenkins
- Imagen propia (`jenkins/Dockerfile`) basada en `jenkins/jenkins:lts-jdk17` con Docker CLI, el plugin Compose y los plugins de `plugins.txt`.
- Usa el socket de Docker del equipo (`/var/run/docker.sock`) para construir y levantar los contenedores del proyecto.
- Etapas del `Jenkinsfile`: Checkout → Pruebas unitarias → Construir imágenes → Levantar contenedores → Verificar comunicación. Al final siempre guarda `compose-logs.txt` como artefacto y apaga los contenedores.
- Disparo: *Poll SCM* (`H/5 * * * *`) o webhook de GitHub.

### 3.3 Travis CI
- Entorno Ubuntu Jammy con Node.js 20 y el servicio `docker`.
- Pasos: `npm ci` → `npm test` → `docker compose up -d --build` → `scripts/verificar-comunicacion.sh` → `docker compose down`.
- Activación: entrar a https://app.travis-ci.com con la cuenta de GitHub, autorizar la aplicación y activar el repositorio `Proyecto-1`. Cada push a `main` lanza una ejecución.

### 3.4 Codeship Pro
- `codeship-services.yml` define los servicios `app`, `nginx` (depende de `app`) y `tests`.
- `codeship-steps.yml` define dos pasos: `pruebas-unitarias` (en `tests`) y `comunicacion-nginx-app` (desde `nginx` consulta `http://app:3000/health` y `http://localhost/`).
- Estos archivos también se pueden ejecutar localmente con la herramienta `jet` de Codeship (`jet steps`).

### 3.5 GitHub Actions
- Trabajo `pruebas`: Node.js 20, `npm ci`, `npm test`.
- Trabajo `contenedores` (depende de `pruebas`): levanta app + nginx y ejecuta la verificación.
- Trabajo `jenkins-imagen`: comprueba que la imagen de Jenkins se sigue construyendo.

---

## 4. Problemas encontrados y sugerencias de solución

### 4.1 Problemas del proyecto

| Problema | Causa | Solución aplicada / sugerida |
|---|---|---|
| `docker compose up` construía Jenkins en lugar de la app | En la Entrega 2 el `Dockerfile` de Jenkins se subió en la raíz y sobrescribió el de Node.js | Mover la imagen de Jenkins a `jenkins/Dockerfile` y restaurar el `Dockerfile` de la app |
| `docker-compose.jenkins.yml` fallaba con *path not found* | Apuntaba a `./jenkins`, carpeta que no existía | Crear la carpeta `jenkins/` con `Dockerfile` y `plugins.txt` |
| Las pruebas dejaban el puerto 3000 ocupado | `app.js` llamaba a `listen()` al importarse | Escuchar solo si `require.main === module` y exportar la app |
| nginx devolvía 502 al arrancar | nginx arranca antes de que Node esté listo | Reintentos en `verificar-comunicacion.sh` y `HEALTHCHECK` en la app |
| La prueba de punta a punta fallaba con `Connection refused` | Dentro del contenedor Alpine, `localhost` apunta a IPv6 (`::1`) y nginx solo escucha en IPv4 | Usar `http://127.0.0.1/` en `verificar-comunicacion.sh` y `codeship-steps.yml` |

### 4.2 Problemas frecuentes por herramienta

| Herramienta | Síntoma | Solución |
|---|---|---|
| Docker | `port is already allocated` | Liberar 8080/8081 o cambiar el puerto publicado en el compose |
| Docker | `Cannot connect to the Docker daemon` | Abrir Docker Desktop y esperar a que diga *Running* |
| Jenkins | `docker: command not found` | Reconstruir: `docker compose -f docker-compose.jenkins.yml up -d --build` |
| Jenkins | `permission denied` en `/var/run/docker.sock` | Mantener `user: root` en el servicio de Jenkins |
| Jenkins | El pipeline no se dispara solo | Activar *Poll SCM* o exponer Jenkins con un túnel para el webhook |
| Travis CI | El repositorio no aparece | En travis-ci.com: *Settings* → *Sync account*; revisar permisos de la app de GitHub |
| Travis CI | *Builds have been temporarily disabled* / sin créditos | Travis ya no tiene plan gratuito permanente: usar el periodo de prueba, solicitar créditos para código abierto o los beneficios de GitHub Student Developer Pack |
| Travis CI | `docker compose: command not found` | El `.travis.yml` instala `docker-compose-plugin` si no está disponible |
| Codeship | No es posible registrarse | Servicio retirado (ver 4.3) |
| GitHub Actions | El trabajo `contenedores` falla | Revisar el paso *Verificar comunicación*: el script imprime los logs de los contenedores |

### 4.3 Nota sobre Codeship

CloudBees cerró los registros nuevos de Codeship y **retiró el servicio el 31 de enero de 2026**, recomendando migrar a CloudBees Unify. Por eso no es posible conectar este repositorio a Codeship en vivo. Para cumplir con el requisito se dejaron en el repositorio los archivos de configuración de Codeship Pro (`codeship-services.yml` y `codeship-steps.yml`), escritos con la misma lógica que los demás pipelines, y la verificación equivalente en la nube se realiza con **GitHub Actions**, que es gratuito para repositorios públicos.

---

## 5. Responsabilidades

| Integrante | Responsabilidades |
|---|---|
| Andres Mauricio Torres | Programación de la API, contenedores Docker, configuración de Jenkins, Travis CI, Codeship y GitHub Actions, documentación |
| Andres Mauricio Torres |  pruebas y evidencias de Jenkins)|
| Andres Mauricio Torres |  documento final y sustentación) |

---

## 6. Opiniones y comparación de herramientas

| Criterio | Jenkins | Travis CI | Codeship | GitHub Actions |
|---|---|---|---|---|
| Instalación | Hay que instalarlo y mantenerlo (aquí, en un contenedor) | Ninguna, servicio en la nube | Ninguna, servicio en la nube | Ninguna, integrado en GitHub |
| Configuración | `Jenkinsfile` (Groovy) + interfaz web | `.travis.yml` | Dos YAML basados en Docker Compose | YAML en `.github/workflows` |
| Costo | Gratuito (software libre), se paga la infraestructura | Plan de pago o créditos | Retirado en 2026 | Gratuito para repositorios públicos |
| Control | Total: plugins, agentes propios, red local | Limitado al entorno que ofrece | Limitado | Medio, con *runners* propios si se necesitan |
| Integración con Docker | Mediante el socket del equipo | Servicio `docker` | Nativa | Docker preinstalado |

**Opinión del grupo** :

- **Docker** fue la base de todo: al empaquetar la app y nginx en contenedores, los cuatro servidores de CI ejecutan exactamente el mismo entorno que el equipo local.
- **Jenkins** es el más flexible y no depende de servicios externos, pero exige más trabajo de instalación y mantenimiento (permisos del socket de Docker, plugins, disparo con webhooks).
- **Travis CI** es sencillo de configurar con un solo archivo, aunque los cambios en su modelo de precios lo hacen menos atractivo para proyectos académicos.
- **Codeship** tenía un enfoque muy cercano a Docker Compose, pero su retiro muestra el riesgo de depender de un único proveedor en la nube; tener la lógica en un script compartido (`verificar-comunicacion.sh`) facilita cambiar de herramienta.
- **GitHub Actions** resultó la opción más práctica para este proyecto por estar integrada al repositorio y ser gratuita.

---

## 7. Evidencias para la sustentación

Guardar capturas en `docs/evidencias/`:

1. `docker ps` con los contenedores `app` y `nginx` corriendo.
2. Navegador en http://localhost:8080 y http://localhost:8080/health.
3. Jenkins: pipeline `proyecto1-ci` en verde y *Console Output* con "Comunicacion nginx -> app OK".
4. Travis CI: ejecución en verde del repositorio `Proyecto-1`.
5. GitHub Actions: ejecución del flujo **CI** con los tres trabajos en verde.
6. `npm test` con `# pass 3`.
