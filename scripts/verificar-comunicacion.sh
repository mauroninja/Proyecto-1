#!/bin/sh
# Verifica que los dos contenedores se comunican: nginx -> app y cliente -> nginx.
# Lo usan Jenkins, Travis CI y GitHub Actions.
set -e

# Funciona con Docker Compose v2 ("docker compose") o v1 ("docker-compose")
if docker compose version >/dev/null 2>&1; then
  DC="docker compose"
else
  DC="docker-compose"
fi

for i in 1 2 3 4 5 6 7 8 9 10; do
  if $DC exec -T nginx wget -qO- http://app:3000/health; then
    echo ""
    echo "Comunicacion nginx -> app OK"
    break
  fi
  if [ "$i" = "10" ]; then
    echo "nginx no pudo comunicarse con app"
    $DC logs --no-color
    exit 1
  fi
  echo "Intento $i fallido, reintentando en 3 s..."
  sleep 3
done

# Prueba de punta a punta: desde fuera hacia nginx (puerto 8080), que reenvia a la app
RESPUESTA=$($DC exec -T nginx wget -qO- http://localhost/)
echo "$RESPUESTA"
echo "$RESPUESTA" | grep -q "Hola desde el contenedor" && echo "Prueba de punta a punta OK"
