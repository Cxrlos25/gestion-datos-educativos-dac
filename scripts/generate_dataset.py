#!/usr/bin/env python3
"""Generador reproducible de los CSV sinteticos del proyecto DAC.

Ejecutar desde la raiz:
    python scripts/generate_dataset.py

La semilla fija permite regenerar el escenario. No usa datos reales.
"""
from pathlib import Path
import csv, random
from datetime import date, timedelta
from collections import defaultdict

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "datasets"
OUT.mkdir(exist_ok=True)
random.seed(20261229)

def save(name, rows, fields):
    with (OUT / name).open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields, lineterminator="\n")
        w.writeheader()
        w.writerows(rows)

# Catalogos institucionales
levels = [{"id_nivel":1,"nombre_nivel":"Primaria"},
          {"id_nivel":2,"nombre_nivel":"Secundaria"}]
grades = ([{"id_grado":i,"id_nivel":1,"numero_grado":i,"nombre_grado":f"{i}.° de primaria"} for i in range(1,7)] +
          [{"id_grado":i+6,"id_nivel":2,"numero_grado":i,"nombre_grado":f"{i}.° de secundaria"} for i in range(1,6)])
sections, sid = [], 1
for g in grades:
    for code in ("A","B"):
        sections.append({"id_seccion":sid,"id_grado":g["id_grado"],"codigo_seccion":code,
                         "capacidad_referencial":25 if g["id_nivel"]==1 else 20})
        sid += 1

dates, periods = [], []
day = date(2026,3,2)
for p in range(4):
    block = []
    while len(block) < 45:
        if day.weekday() < 5:
            block.append(day)
        day += timedelta(days=1)
    dates.extend(block)
    periods.append({"id_periodo":p+1,"id_anio":2026,"numero_periodo":p+1,
                    "nombre_periodo":f"{p+1}.° bimestre","fecha_inicio":block[0].isoformat(),
                    "fecha_fin":block[-1].isoformat()})
    # Receso simulado entre bimestres: dos semanas despues de los dos primeros,
    # una semana despues del tercero. No representa el calendario oficial.
    recess_weekdays = 10 if p in (0,1) else (5 if p == 2 else 0)
    skipped = 0
    while skipped < recess_weekdays:
        if day.weekday() < 5:
            skipped += 1
        day += timedelta(days=1)
years = [{"id_anio":2026,"anio":2026,"fecha_inicio":"2026-03-02","fecha_fin":"2026-12-18","estado":"SIMULADO"}]
primary = ["Matemática","Comunicación","Personal Social","Ciencia y Tecnología","Educación Física","Arte y Cultura","Educación Religiosa","Inglés"]
secondary = ["Matemática","Comunicación","Inglés","Ciencia y Tecnología","Ciencias Sociales","Desarrollo Personal, Ciudadanía y Cívica","Educación Física","Arte y Cultura","Educación para el Trabajo","Educación Religiosa"]
courses, cid = [], 1
for level, names in ((1,primary),(2,secondary)):
    for name in names:
        courses.append({"id_curso":cid,"id_nivel":level,"nombre_curso":name,"estado":"ACTIVO"})
        cid += 1

first = ["Alessandro","Andrea","Ángel","Camila","Daniel","Diego","Elena","Fabiana","Gabriel","Lucía","Mateo","Valeria","Sebastián","Mariana","Thiago","Sofía","Adrián","Alondra","Bruno","Daniela","Emilio","Fernanda","Joaquín","Jimena","Leonardo","Mía","Nicolás","Paula","Renato","Ximena","Ariana","Benjamín","Claudia","David","Estefanía","Franco","Isabella","Juan","Kiara","Luis","María","Óscar","Patricia","Rodrigo","Samuel","Tatiana","Victoria","Yamila","Zoe","Milagros"]
middle = ["Alex","Ariana","Belén","César","Danna","Eduardo","Fabiola","Gael","Hugo","Irene","Javier","Karen","Liam","Micaela","Noah","Olivia","Piero","Rafael","Salvador","Teresa"]
last = ["Alarcón","Alvarado","Arias","Benavides","Cáceres","Campos","Castillo","Chávez","Córdova","Dávila","Delgado","Espinoza","Fernández","Flores","García","Gómez","Gonzales","Guerrero","Huamán","López","Mendoza","Morales","Navarro","Núñez","Ortega","Paredes","Pérez","Quispe","Ramírez","Ramos","Reyes","Ríos","Rivera","Salazar","Sánchez","Soto","Torres","Valdez","Vargas","Vásquez","Vega","Velásquez","Villanueva","Zambrano","Zárate","Aguilar","Bravo","Cabrera","Cárdenas","Fuentes"]

students, student_section, stid = [], {}, 1
grade_by_id = {g["id_grado"]:g for g in grades}
for sec in sections:
    g = grade_by_id[sec["id_grado"]]
    for _ in range(sec["capacidad_referencial"]):
        age = (6 + g["numero_grado"] - 1 + random.choice([-1,0,0,0,1])) if g["id_nivel"]==1 else (11 + g["numero_grado"] + random.choice([-1,0,0,1]))
        dob = date(2026-age, random.randint(1,12), random.randint(1,25))
        students.append({"id_estudiante":stid,"codigo_estudiante":f"DAC-2026-{stid:04d}",
                         "nombres":random.choice(first)+" "+random.choice(middle),
                         "apellidos":" ".join(random.sample(last,2)),
                         "fecha_nacimiento":dob.isoformat(),"estado":"ACTIVO"})
        student_section[stid] = sec["id_seccion"]
        stid += 1

teacher_first = ["Ana","Carlos","Carmen","Cecilia","César","Diana","Eduardo","Elisa","Enrique","Erika","Fernando","Gloria","Héctor","Inés","Jorge","Julia","Laura","Luis","Manuel","María","Miguel","Patricia","Raúl","Rosa","Sergio","Silvia","Teresa","Víctor","Walter","Yolanda"]
teacher_last = ["Aguilar","Alvarado","Arias","Benites","Campos","Castro","Cruz","Díaz","Flores","García","Gómez","Gutiérrez","Herrera","López","Mendoza","Morales","Navarro","Paredes","Pérez","Quispe","Ramírez","Reyes","Rojas","Salazar","Sánchez","Torres","Vargas","Vega","Vera","Zapata"]
teachers = [{"id_docente":i+1,"codigo_docente":f"DOC-{i+1:03d}","nombres":teacher_first[i],
             "apellidos":random.choice(teacher_last)+" "+random.choice(teacher_last),
             "especialidad_referencial":"Educación primaria" if i<15 else "Educación secundaria","estado":"ACTIVO"} for i in range(30)]

by_level = defaultdict(list)
for c in courses: by_level[c["id_nivel"]].append(c)
assignments, assignment_map, aid = [], {}, 1
for sec in sections:
    g = grade_by_id[sec["id_grado"]]
    pool = list(range(1,16)) if g["id_nivel"]==1 else list(range(16,31))
    for c in by_level[g["id_nivel"]]:
        assignments.append({"id_asignacion":aid,"id_docente":random.choice(pool),"id_curso":c["id_curso"],
                            "id_seccion":sec["id_seccion"],"id_anio":2026})
        assignment_map[(sec["id_seccion"],c["id_curso"])] = aid
        aid += 1

enrollments = [{"id_matricula":s["id_estudiante"],"id_estudiante":s["id_estudiante"],
                "id_seccion":student_section[s["id_estudiante"]],"id_anio":2026,
                "fecha_matricula":"2026-02-20","estado":"MATRICULADO"} for s in students]
sessions = [{"id_sesion":i+1,"id_periodo":i//45+1,"fecha_sesion":d.isoformat(),
             "numero_sesion":i%45+1,"tipo_sesion":"REGULAR"} for i,d in enumerate(dates)]

attendance, aid = [], 1
for s in students:
    for session in sessions:
        status = random.choices(["PRESENTE","TARDANZA","FALTA_JUSTIFICADA","FALTA_INJUSTIFICADA"],
                                weights=[.925,.025,.03,.02],k=1)[0]
        attendance.append({"id_asistencia":aid,"id_matricula":s["id_estudiante"],
                           "id_sesion":session["id_sesion"],"estado_asistencia":status,"observacion":""})
        aid += 1

grades_out, gid = [], 1
for s in students:
    sec = next(x for x in sections if x["id_seccion"]==student_section[s["id_estudiante"]])
    g = grade_by_id[sec["id_grado"]]
    for c in by_level[g["id_nivel"]]:
        assignment = assignment_map[(sec["id_seccion"],c["id_curso"])]
        mean = 14.6 if g["id_nivel"]==1 else 13.9
        subject_delta = ((c["id_curso"]*7)%9-4)*.18
        for p in periods:
            score = max(5.0,min(20.0,round(random.gauss(mean+subject_delta+(p["id_periodo"]-1)*.12,2.35),1)))
            grades_out.append({"id_calificacion":gid,"id_matricula":s["id_estudiante"],
                               "id_asignacion":assignment,"id_periodo":p["id_periodo"],"nota_final":f"{score:.1f}"})
            gid += 1

specs = [
("niveles.csv",levels,["id_nivel","nombre_nivel"]),("grados.csv",grades,["id_grado","id_nivel","numero_grado","nombre_grado"]),
("secciones.csv",sections,["id_seccion","id_grado","codigo_seccion","capacidad_referencial"]),
("anios_academicos.csv",years,["id_anio","anio","fecha_inicio","fecha_fin","estado"]),
("periodos.csv",periods,["id_periodo","id_anio","numero_periodo","nombre_periodo","fecha_inicio","fecha_fin"]),
("estudiantes.csv",students,["id_estudiante","codigo_estudiante","nombres","apellidos","fecha_nacimiento","estado"]),
("docentes.csv",teachers,["id_docente","codigo_docente","nombres","apellidos","especialidad_referencial","estado"]),
("cursos.csv",courses,["id_curso","id_nivel","nombre_curso","estado"]),
("matriculas.csv",enrollments,["id_matricula","id_estudiante","id_seccion","id_anio","fecha_matricula","estado"]),
("asignaciones_docentes.csv",assignments,["id_asignacion","id_docente","id_curso","id_seccion","id_anio"]),
("sesiones_clase.csv",sessions,["id_sesion","id_periodo","fecha_sesion","numero_sesion","tipo_sesion"]),
("asistencias.csv",attendance,["id_asistencia","id_matricula","id_sesion","estado_asistencia","observacion"]),
("calificaciones.csv",grades_out,["id_calificacion","id_matricula","id_asignacion","id_periodo","nota_final"])]
for name, rows, fields in specs: save(name,rows,fields)
print("Dataset regenerado:",len(students),"estudiantes,",len(attendance),"asistencias,",len(grades_out),"calificaciones.")
