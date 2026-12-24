
db = db.getSiblingDB("sanidad_madrid");

// 1. Hospitales de Madrid ordenados por nombre

printjson(db.hospitales.find(
    { municipio: "Madrid" },
    { nombre: 1, municipio: 1, distrito: 1, direccion: 1 }
).sort({ nombre: 1 }).toArray());


// 2. Centros vinculados al Hospital La Paz

printjson(db.centros.find(
    { hospitales_vinculados: "CH0041" },
    { nombre: 1, municipio: 1, distrito: 1 }
).sort({ nombre: 1 }).toArray());


// 3. Hospitales que ofrecen Dermatologia y area en la que figura

printjson(db.especialidades.findOne({ _id: "E01" }));

printjson(db.hospitales.find(
    { "especialidades.id_especialidad": "E01" },
    { nombre: 1, "especialidades.$": 1 }
).sort({ nombre: 1 }).toArray());


// 4. Especialidades medicas del Hospital Ramon y Cajal

printjson(db.hospitales.aggregate([
    { $match: { _id: "CH0049" } },
    { $unwind: "$especialidades" },
    { $match: { "especialidades.area_asistencial": "Médica" } },
    { $lookup: {
        from: "especialidades",
        localField: "especialidades.id_especialidad",
        foreignField: "_id",
        as: "especialidad"
    }},
    { $unwind: "$especialidad" },
    { $project: {
        _id: 0,
        hospital: "$nombre",
        especialidad: "$especialidad.nombre",
        area_asistencial: "$especialidades.area_asistencial"
    }},
    { $sort: { especialidad: 1 } }
]).toArray());


// 5. Hospitales con especialidades medicas y quirurgicas

printjson(db.hospitales.find(
    { "especialidades.area_asistencial": { $all: ["Médica", "Quirúrgica"] } },
    { nombre: 1, municipio: 1 }
).sort({ nombre: 1 }).toArray());


// 6. Centros del distrito Fuencarral-El Pardo y su hospital

printjson(db.centros.aggregate([
    { $match: { municipio: "Madrid", distrito: "Fuencarral-El Pardo" } },
    { $lookup: {
        from: "hospitales",
        localField: "hospitales_vinculados",
        foreignField: "_id",
        as: "hospitales"
    }},
    { $project: {
        nombre: 1,
        municipio: 1,
        distrito: 1,
        "hospitales._id": 1,
        "hospitales.nombre": 1
    }}
]).toArray());
