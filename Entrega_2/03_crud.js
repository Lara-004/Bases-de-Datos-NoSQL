
db = db.getSiblingDB("sanidad_madrid");

// 1. Insertar un centro periferico

printjson(db.centros.insertOne({
    _id: "C_PRUEBA",
    nombre: "Centro de Especialidades de Prueba",
    municipio: "Madrid",
    distrito: "Fuencarral-El Pardo",
    direccion: "Dirección de prueba",
    hospitales_vinculados: ["CH0041"],
    especialidades: [
        {
            id_especialidad: "E01",
            area_asistencial: "Quirúrgica"
        },
        {
            id_especialidad: "E06",
            area_asistencial: "Quirúrgica"
        }
    ]
}));

printjson(db.centros.findOne({ _id: "C_PRUEBA" }));
print(db.centros.countDocuments());


// 2. Insertar una especialidad

printjson(db.especialidades.insertOne({
    _id: "E11",
    nombre: "Cirugía ortopédica y Traumatología"
}));

printjson(db.especialidades.findOne({ _id: "E11" }));
print(db.especialidades.countDocuments());


// 3. Actualizar el codigo postal de un centro

printjson(db.centros.updateOne(
    { _id: "C_PRUEBA" },
    { $set: { codigo_postal: "28046" } }
));

printjson(db.centros.findOne({ _id: "C_PRUEBA" }));


// Crear hospital de prueba

printjson(db.hospitales.insertOne({
    _id: "H_PRUEBA",
    nombre: "Hospital Universitario de Prueba",
    municipio: "Madrid",
    distrito: "Retiro",
    direccion: "Dirección de prueba",
    codigo_postal: "28007",
    especialidades: [
        {
            id_especialidad: "E05",
            area_asistencial: "Médica"
        },
        {
            id_especialidad: "E06",
            area_asistencial: "Quirúrgica"
        }
    ]
}));


// 4. Añadir una especialidad a un hospital

printjson(db.hospitales.updateOne(
    { _id: "H_PRUEBA" },
    {
        $addToSet: {
            especialidades: {
                id_especialidad: "E11",
                area_asistencial: "Quirúrgica"
            }
        }
    }
));

printjson(db.hospitales.findOne({ _id: "H_PRUEBA" }));


// 5. Eliminar el centro de prueba

printjson(db.centros.deleteOne({ _id: "C_PRUEBA" }));

printjson(db.centros.findOne({ _id: "C_PRUEBA" }));
print(db.centros.countDocuments());


// 6. Eliminar el hospital de prueba

printjson(db.hospitales.deleteOne({ _id: "H_PRUEBA" }));

printjson(db.hospitales.findOne({ _id: "H_PRUEBA" }));
print(db.hospitales.countDocuments());


// Comprobar referencias a Traumatologia

let refHospitales = db.hospitales.countDocuments({
    "especialidades.id_especialidad": "E11"
});

let refCentros = db.centros.countDocuments({
    "especialidades.id_especialidad": "E11"
});

print(refHospitales);
print(refCentros);


// Eliminar Traumatologia si no tiene referencias

if (refHospitales === 0 && refCentros === 0) {
    printjson(db.especialidades.deleteOne({ _id: "E11" }));
}


// Recuento final

print(db.hospitales.countDocuments());
print(db.centros.countDocuments());
print(db.especialidades.countDocuments());
