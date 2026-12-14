
import csv
import json

# Leer los archivos CSV
def leer_csv(nombre):
    with open(nombre, encoding="utf-8-sig") as f:
        return list(csv.DictReader(f, delimiter=";"))


hospitales = leer_csv("hospitales.csv")
centros = leer_csv("centros.csv")
especialidades = leer_csv("especialidades.csv")
vinculaciones = leer_csv("vinculaciones.csv")
oferta = leer_csv("oferta_asistencial.csv")


# Obtener las especialidades de cada entidad
def obtener_especialidades(id_entidad):
    return [
        {
            "id_especialidad": o["id_especialidad"],
            "area_asistencial": o["area_asistencial"]
        }
        for o in oferta
        if o["id_entidad"] == id_entidad
    ]


# Documentos de hospitales
for h in hospitales:
    h["_id"] = h.pop("id_hospital")
    h["especialidades"] = obtener_especialidades(h["_id"])


# Documentos de centros
for c in centros:
    c["_id"] = c.pop("id_centro")

    c["hospitales_vinculados"] = [
        v["id_hospital"]
        for v in vinculaciones
        if v["id_centro"] == c["_id"]
    ]

    c["especialidades"] = obtener_especialidades(c["_id"])


# Documentos de especialidades
for e in especialidades:
    e["_id"] = e.pop("id_especialidad")


# Guardar los documentos en JSON
def guardar_json(nombre, datos):
    with open(nombre, "w", encoding="utf-8") as f:
        json.dump(datos, f, ensure_ascii=False, indent=4)


guardar_json("hospitales.json", hospitales)
guardar_json("centros.json", centros)
guardar_json("especialidades.json", especialidades)


# Comprobar los resultados
print("Hospitales:", len(hospitales))
print("Centros:", len(centros))
print("Especialidades:", len(especialidades))

print("Asociaciones hospitalarias:",
      sum(len(h["especialidades"]) for h in hospitales))

print("Asociaciones perifericas:",
      sum(len(c["especialidades"]) for c in centros))

print("Archivos generados correctamente")
