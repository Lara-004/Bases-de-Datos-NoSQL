use sanidad_madrid;

db.hospitales.aggregate([
  {
    $match: {
      municipio: "Madrid",
      distrito: "Fuencarral-El Pardo",
      especialidades: {
        $elemMatch: { id_especialidad: "E01", area_asistencial: "Quirúrgica" }
      }
    }
  },
  {
    $project: {
      _id: 1,
      tipo: "Hospital",
      nombre: 1,
      municipio: 1,
      distrito: 1,
      direccion: 1,
      especialidad_id: "E01",
      area_asistencial: "Quirúrgica"
    }
  },
  {
    $unionWith: {
      coll: "centros",
      pipeline: [
        {
          $match: {
            municipio: "Madrid",
            distrito: "Fuencarral-El Pardo",
            especialidades: {
              $elemMatch: { id_especialidad: "E01", area_asistencial: "Quirúrgica" }
            }
          }
        },
        {
          $project: {
            _id: 1,
            tipo: "Centro de especialidades",
            nombre: 1,
            municipio: 1,
            distrito: 1,
            direccion: 1,
            especialidad_id: "E01",
            area_asistencial: "Quirúrgica",
            hospitales_vinculados: 1
          }
        }
      ]
    }
  }
]);