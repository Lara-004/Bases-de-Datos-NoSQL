## Copiar los JSON al contenedor

docker cp hospitales.json mongo:/tmp/hospitales.json
docker cp centros.json mongo:/tmp/centros.json
docker cp especialidades.json mongo:/tmp/especialidades.json

## Cargar hospitales

docker exec -it mongo mongoimport --username cristian --authenticationDatabase admin --db sanidad_madrid --collection hospitales --file /tmp/hospitales.json --jsonArray

## Cargar centros

docker exec -it mongo mongoimport --username cristian --authenticationDatabase admin --db sanidad_madrid --collection centros --file /tmp/centros.json --jsonArray

## Cargar especialidades

docker exec -it mongo mongoimport --username cristian --authenticationDatabase admin --db sanidad_madrid --collection especialidades --file /tmp/especialidades.json --jsonArray