"""Genera el catálogo seleccionado a partir del CSV institucional y datos contrastados.
Uso: python generar.py ruta_al_csv_original [carpeta_salida]
Solo requiere Python 3 (biblioteca estándar)."""
import csv
import sys
from pathlib import Path
from collections import Counter, defaultdict

ESPECIALIDADES = [
    ('E01','Dermatología'), ('E02','Psiquiatría'), ('E03','Pediatría'),
    ('E04','Alergología'), ('E05','Neurología'), ('E06','Oftalmología'),
    ('E07','Neurocirugía'), ('E08','Cirugía pediátrica'),
    ('E09','Angiología y Cirugía Vascular'), ('E10','Cirugía maxilofacial')]
# Cada conjunto de números refleja las carteras de servicios de las memorias de 2024.
# Identificador, denominación, distrito de Madrid, especialidades médicas, quirúrgicas.
HOSPITALES = [
    ('CH0041','Hospital Universitario La Paz','Fuencarral-El Pardo',[2,3,4,5],[1,6,7,8,9,10]),
    ('CH0049','Hospital Universitario Ramón y Cajal','Fuencarral-El Pardo',[1,2,3,4,5],[6,7,8,9,10]),
    ('CH0053','Hospital Clínico San Carlos','Moncloa-Aravaca',[2,3,4,5],[1,6,7,8,9,10]),
    ('CH0075','Hospital Universitario de Getafe','',[2,3,4,5],[1,6,7,9]),
    ('CH0086','Hospital Universitario de Fuenlabrada','',[2,3,4,5],[1,6]),
    ('CH0034','Hospital General Universitario Gregorio Marañón','Retiro',[2,3,4,5],[1,6,7,8,9,10])]
# Identificadores internos. Las especialidades de cada CEP se verifican por separado;
# el área se normaliza según la clasificación del servicio del hospital vinculado.
CENTROS = [
    ('C01','José Marvá','Madrid','Tetuán','Calle Bravo Murillo, 317','CH0041',[1,4,5,6]),
    ('C02','Peñagrande','Madrid','Fuencarral-El Pardo','Calle Isla de Cerdeña, s/n','CH0041',[1,5,6]),
    ('C03','Colmenar Viejo Sur','Colmenar Viejo','','Calle Doctor Cecilio de la Morena Arranz, 2','CH0041',[1,5,6]),
    ('C04','Emigrantes','Madrid','Hortaleza','Calle Arequipa, 30','CH0049',[1,5,6]),
    ('C05','Modesto Lafuente','Madrid','Chamberí','Calle Modesto Lafuente, 21','CH0053',[1,2,5,6]),
    ('C06','Avenida de Portugal','Madrid','Latina','Avenida de Portugal, 155','CH0053',[1,3,5,6]),
    ('C07','Los Ángeles','Getafe','','Avenida de los Ángeles, 53','CH0075',[1,5,6]),
    ('C08','El Arroyo','Fuenlabrada','','Calle Comunidad de Madrid, 10','CH0086',[2,3,4,6])]

def eid(n): return f'E{n:02d}'

def leer_csv(ruta):
    with open(ruta,encoding='utf-8-sig',newline='') as f:
        return list(csv.DictReader(f,delimiter=';'))

def guardar(ruta,cabecera,filas):
    with open(ruta,'w',encoding='utf-8-sig',newline='') as f:
        w=csv.writer(f,delimiter=';'); w.writerow(cabecera); w.writerows(filas)

def generar(origen,destino):
    registros=leer_csv(origen)
    por_hospital=defaultdict(list)
    for r in registros:
        por_hospital[r['centro_nro_registro']].append(r)
    nombres=dict(ESPECIALIDADES)
    hospitales=[]; centros=[]; vinculaciones=[]; oferta=[]; areas={}
    for hid,nombre,distrito,med,quir in HOSPITALES:
        rs=por_hospital[hid]
        if not rs: raise ValueError(f'No encontrado: {hid}')
        r=rs[0]
        assert r['centro_tipo']=='Hospital general'
        assert len({(x['municipio_nombre'],x['direccion_vial_nombre'],x['direccion_vial_nro']) for x in rs})==1
        direccion=' '.join(r[x] for x in ('direccion_vial_tipo','direccion_vial_nombre','direccion_vial_nro') if r[x]).strip()
        hospitales.append((hid,nombre,r['municipio_nombre'],distrito,direccion,r['direccion_codigo_postal']))
        areas[hid]={**{eid(i):'Médica' for i in med},**{eid(i):'Quirúrgica' for i in quir}}
        originales={x['oferta_asistecial'].strip().casefold() for x in rs}
        presentes={e for e,n in ESPECIALIDADES if n.casefold() in originales}
        assert presentes==set(areas[hid]), f'Diferencia respecto al CSV original: {hid}'
        oferta.extend((hid,e,areas[hid][e]) for e in sorted(presentes))
    for cid,nombre,municipio,distrito,direccion,hid,servicios in CENTROS:
        centros.append((cid,nombre,municipio,distrito,direccion))
        vinculaciones.append((cid,hid))
        oferta.extend((cid,eid(n),areas[hid][eid(n)]) for n in sorted(servicios))
    # Comprobaciones de cardinalidad, integridad y cobertura.
    hs={r[0] for r in hospitales}; cs={r[0] for r in centros}; es=set(nombres)
    assert len(hs)==len(hospitales)==6 and len(cs)==len(centros)==8
    assert hs.isdisjoint(cs) and len(es)==len(ESPECIALIDADES)==10
    assert len({h for c,h in vinculaciones})>=4
    assert len({r[2] for r in hospitales+centros})>=3
    assert len(set(vinculaciones))==len(vinculaciones)==8
    assert all(c in cs and h in hs for c,h in vinculaciones)
    assert len({(x,e) for x,e,a in oferta})==len(oferta)
    assert all(x in hs|cs and e in es and a in {'Médica','Quirúrgica'} for x,e,a in oferta)
    assert all({a for x,e,a in oferta if x==h}=={'Médica','Quirúrgica'} for h in hs)
    assert all(any(x==c for x,e,a in oferta) for c in cs)
    assert len({e for x,e,a in oferta if x in hs and a=='Médica'})>=4
    assert len({e for x,e,a in oferta if x in hs and a=='Quirúrgica'})>=4
    assert set(e for x,e,a in oferta if x in hs)==es
    frecuencias=Counter(e for x,e,a in oferta if x in hs)
    assert sum(n>=3 for n in frecuencias.values())>=3
    assert all(all(v.strip() for i,v in enumerate(r) if i!=3) and (r[2]!='Madrid' or r[3]) for r in hospitales+centros)
    tablas={
      'hospitales.csv':(('id_hospital','nombre','municipio','distrito','direccion','codigo_postal'),hospitales),
      'centros.csv':(('id_centro','nombre','municipio','distrito','direccion'),centros),
      'especialidades.csv':(('id_especialidad','nombre'),ESPECIALIDADES),
      'vinculaciones.csv':(('id_centro','id_hospital'),vinculaciones),
      'oferta_asistencial.csv':(('id_entidad','id_especialidad','area_asistencial'),oferta)}
    destino.mkdir(parents=True,exist_ok=True)
    for nombre,(cab,filas) in tablas.items():
        guardar(destino/nombre,cab,filas)
        leidas=leer_csv(destino/nombre)
        assert len(leidas)==len(filas)
        assert all(list(r)==list(cab) and None not in r.values() for r in leidas)
        assert [tuple(r.values()) for r in leidas]==[tuple(r) for r in filas]
    print('Filas de origen:',len(registros))
    for nombre,(_,filas) in tablas.items(): print(nombre,len(filas))
    print('Asociaciones hospitalarias:',sum(x in hs for x,e,a in oferta))
    print('Asociaciones periféricas:',sum(x in cs for x,e,a in oferta))
    print('Hospitales por especialidad:',dict(sorted(frecuencias.items())))
    print('Validaciones superadas.')

if __name__=='__main__':
    if len(sys.argv)<2: raise SystemExit(__doc__)
    generar(Path(sys.argv[1]),Path(sys.argv[2]) if len(sys.argv)>2 else Path(__file__).parent)
