#!/usr/bin/env python3
"""Validacion automatizada del dataset sintetico DAC.

Ejecutar desde cualquier directorio:
    python scripts/validate_dataset.py

Genera evidencia/validation_report.json y validation_report.md.
"""
from pathlib import Path
from collections import Counter, defaultdict
from datetime import datetime, timezone
import csv, json, hashlib, shutil, subprocess, sys, tempfile

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "datasets"
EVIDENCE = ROOT / "evidence"
EVIDENCE.mkdir(exist_ok=True)

results = []
details = {}

def check(name, condition, detail=""):
    results.append({"test": name, "status": "PASS" if condition else "FAIL", "detail": detail})
    return bool(condition)

def load(name):
    with (DATA / name).open("r", encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))

def digest(path):
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()

levels = load("niveles.csv")
grades = load("grados.csv")
sections = load("secciones.csv")
years = load("anios_academicos.csv")
periods = load("periodos.csv")
students = load("estudiantes.csv")
teachers = load("docentes.csv")
courses = load("cursos.csv")
enrollments = load("matriculas.csv")
assignments = load("asignaciones_docentes.csv")
sessions = load("sesiones_clase.csv")
attendance = load("asistencias.csv")
marks = load("calificaciones.csv")

level_by_id = {int(x["id_nivel"]): x for x in levels}
grade_by_id = {int(x["id_grado"]): x for x in grades}
section_by_id = {int(x["id_seccion"]): x for x in sections}
student_by_id = {int(x["id_estudiante"]): x for x in students}
course_by_id = {int(x["id_curso"]): x for x in courses}
teacher_by_id = {int(x["id_docente"]): x for x in teachers}
assignment_by_id = {int(x["id_asignacion"]): x for x in assignments}
enrollment_by_id = {int(x["id_matricula"]): x for x in enrollments}
session_by_id = {int(x["id_sesion"]): x for x in sessions}
period_by_id = {int(x["id_periodo"]): x for x in periods}

# Required file format checks
csv_files = sorted(DATA.glob("*.csv"))
check("CSV files present", len(csv_files) == 13, f"{len(csv_files)} CSV files found")
bom_files = [p.name for p in csv_files if p.read_bytes().startswith(b"\xef\xbb\xbf")]
check("UTF-8 without BOM", not bom_files, f"BOM files: {bom_files or 'none'}")
crlf_files = [p.name for p in csv_files if b"\r\n" in p.read_bytes()]
check("LF line endings", not crlf_files, f"CRLF files: {crlf_files or 'none'}")

# Institutional structure
check("500 students", len(students) == 500, f"Observed: {len(students)}")
check("300 primary students", sum(1 for s in students if int(grade_by_id[int(section_by_id[int(next(m['id_seccion'] for m in enrollments if int(m['id_estudiante']) == int(s['id_estudiante'])))] ['id_grado'])]['id_nivel']) == 1) == 300,
      "Expected 300 students assigned to primary sections")
check("200 secondary students", sum(1 for s in students if int(grade_by_id[int(section_by_id[int(next(m['id_seccion'] for m in enrollments if int(m['id_estudiante']) == int(s['id_estudiante'])))] ['id_grado'])]['id_nivel']) == 2) == 200,
      "Expected 200 students assigned to secondary sections")
check("22 sections", len(sections) == 22, f"Observed: {len(sections)}")
check("30 fictional teachers", len(teachers) == 30, f"Observed: {len(teachers)}")
check("18 courses", len(courses) == 18, f"Observed: {len(courses)}")
check("196 course-section assignments", len(assignments) == 196, f"Observed: {len(assignments)}")
check("4 bimesters", len(periods) == 4, f"Observed: {len(periods)}")
check("180 class sessions", len(sessions) == 180, f"Observed: {len(sessions)}")
check("90,000 attendance records", len(attendance) == 90000, f"Observed: {len(attendance)}")
check("17,600 grade records", len(marks) == 17600, f"Observed: {len(marks)}")
check("108,600 principal records", len(students)+len(enrollments)+len(attendance)+len(marks) == 108600,
      f"Observed: {len(students)+len(enrollments)+len(attendance)+len(marks)}")

# Uniqueness and referential integrity
student_ids = [int(x["id_estudiante"]) for x in students]
check("Unique student IDs", len(student_ids) == len(set(student_ids)))
student_codes = [x["codigo_estudiante"] for x in students]
check("Unique student codes", len(student_codes) == len(set(student_codes)))
check("Every student has one 2026 enrollment",
      len(enrollments) == len(students) and {int(x["id_estudiante"]) for x in enrollments} == set(student_ids))
check("Enrollment foreign keys",
      all(int(x["id_estudiante"]) in student_by_id and int(x["id_seccion"]) in section_by_id for x in enrollments))
check("Section capacity distribution",
      all(sum(1 for e in enrollments if int(e["id_seccion"]) == int(sec["id_seccion"]) ) == int(sec["capacidad_referencial"]) for sec in sections))
check("Assignment foreign keys",
      all(int(a["id_docente"]) in teacher_by_id and int(a["id_curso"]) in course_by_id and int(a["id_seccion"]) in section_by_id for a in assignments))
check("Assignment course-level consistency",
      all(int(course_by_id[int(a["id_curso"])]["id_nivel"]) == int(grade_by_id[int(section_by_id[int(a["id_seccion"])]["id_grado"])]["id_nivel"]) for a in assignments))
check("Assignment teacher specialization consistency",
      all((teacher_by_id[int(a["id_docente"])]["especialidad_referencial"] == "Educación primaria") ==
          (int(course_by_id[int(a["id_curso"])]["id_nivel"]) == 1) for a in assignments))

# Period and session checks
period_session_counts = Counter(int(x["id_periodo"]) for x in sessions)
check("45 sessions per bimestre",
      all(period_session_counts[p] == 45 for p in range(1,5)),
      str(dict(sorted(period_session_counts.items()))))
session_dates = [x["fecha_sesion"] for x in sessions]
check("Unique session dates", len(session_dates) == len(set(session_dates)))
check("Sessions reference valid periods",
      all(int(x["id_periodo"]) in period_by_id for x in sessions))
check("Session dates within academic year",
      all(years[0]["fecha_inicio"] <= x["fecha_sesion"] <= years[0]["fecha_fin"] for x in sessions))
check("Periods are chronological and non-overlapping",
      all(periods[i]["fecha_fin"] < periods[i+1]["fecha_inicio"] for i in range(3)))

# Attendance checks
attendance_keys = [(int(x["id_matricula"]), int(x["id_sesion"])) for x in attendance]
check("Unique attendance per enrollment/session", len(attendance_keys) == len(set(attendance_keys)))
check("Attendance foreign keys",
      all(int(x["id_matricula"]) in enrollment_by_id and int(x["id_sesion"]) in session_by_id for x in attendance))
valid_status = {"PRESENTE","TARDANZA","FALTA_JUSTIFICADA","FALTA_INJUSTIFICADA"}
status_counts = Counter(x["estado_asistencia"] for x in attendance)
check("Valid attendance statuses", set(status_counts).issubset(valid_status), str(dict(status_counts)))
check("Complete attendance matrix", len(attendance_keys) == len(students)*len(sessions))

# Grade checks
grade_keys = [(int(x["id_matricula"]), int(x["id_asignacion"]), int(x["id_periodo"])) for x in marks]
check("Unique student/course/period grade", len(grade_keys) == len(set(grade_keys)))
check("Grade range 0-20", all(0 <= float(x["nota_final"]) <= 20 for x in marks))
check("Grade period foreign keys", all(int(x["id_periodo"]) in period_by_id for x in marks))
check("Grade enrollment and assignment foreign keys",
      all(int(x["id_matricula"]) in enrollment_by_id and int(x["id_asignacion"]) in assignment_by_id for x in marks))
enrollment_section = {int(x["id_matricula"]): int(x["id_seccion"]) for x in enrollments}
check("Grade assignment belongs to student's section",
      all(enrollment_section[int(x["id_matricula"])] == int(assignment_by_id[int(x["id_asignacion"])]["id_seccion"]) for x in marks))
expected_grade_count = 300*8*4 + 200*10*4
check("Expected grade volume by level/course/period", len(marks) == expected_grade_count,
      f"Formula: 300x8x4 + 200x10x4 = {expected_grade_count}")

# SQL, Excel and Power BI package checks
sql_files = sorted((ROOT / "database").glob("*.sql"))
check("Five SQL scripts present", len(sql_files) == 5, f"Observed: {len(sql_files)}")
import_sql = (ROOT / "database" / "02_carga_csv_mysql.sql").read_text(encoding="utf-8")
referenced_csvs = set(__import__("re").findall(r"LOAD DATA LOCAL INFILE '([^']+)'", import_sql))
existing_csvs = {str(p.relative_to(ROOT)) for p in DATA.glob("*.csv")}
check("Every SQL import path exists", referenced_csvs == existing_csvs,
      f"SQL paths: {len(referenced_csvs)}; CSV files: {len(existing_csvs)}")
check("SQL load keeps foreign-key checks enabled", "FOREIGN_KEY_CHECKS = 0" not in import_sql)
views_sql = (ROOT / "database" / "05_vistas_power_bi.sql").read_text(encoding="utf-8")
check("Power BI quality view defined", "vw_calidad_datos" in views_sql)
try:
    from zipfile import ZipFile
    from xml.etree import ElementTree as ET

    xlsx = ROOT / "excel" / "validacion_datos.xlsx"

    with ZipFile(xlsx) as book:
        valid_zip = book.testzip() is None
        xml = ET.fromstring(book.read("xl/workbook.xml"))

    ns = {"m": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}
    sheets = {
        item.attrib["name"]
        for item in xml.findall(".//m:sheets/m:sheet", ns)
    }

    check("Excel workbook opens", valid_zip)
    expected_sheets = {
        "Resumen", "Reglas", "Muestra_estudiantes",
        "Muestra_asistencia", "Muestra_notas", "Catalogo_cursos"
    }
    check("Excel expected sheets", expected_sheets.issubset(sheets), str(sorted(sheets)))

except Exception as exc:
    check("Excel workbook opens", False, str(exc))

try:
    json.loads((ROOT / "powerbi" / "tema_dac.json").read_text(encoding="utf-8"))
    check("Power BI theme JSON valid", True)
except Exception as exc:
    check("Power BI theme JSON valid", False, str(exc))

dax_text = (ROOT / "powerbi" / "medidas_dax.dax").read_text(encoding="utf-8")
check("DAX includes core measures", all(x in dax_text for x in ["Estudiantes matriculados =", "Promedio academico =", "Asistencia efectiva % =", "Aprobacion % =", "Incidencias detectadas ="]))
check("PBIX not misrepresented", not list((ROOT / "powerbi").glob("*.pbix")),
      "No PBIX included; Power BI Desktop build is pending." )

# Reproducibility: generate in a temporary clone and compare all CSV hashes.
with tempfile.TemporaryDirectory(prefix="dac-repro-") as tmp:
    tmp_root = Path(tmp) / "project"
    shutil.copytree(ROOT / "scripts", tmp_root / "scripts")
    (tmp_root / "datasets").mkdir(parents=True)
    run = subprocess.run([sys.executable, str(tmp_root / "scripts" / "generate_dataset.py")],
                         cwd=tmp_root, capture_output=True, text=True)
    reproducible = run.returncode == 0
    if reproducible:
        for current in sorted(DATA.glob("*.csv")):
            regenerated = tmp_root / "datasets" / current.name
            if not regenerated.exists() or digest(current) != digest(regenerated):
                reproducible = False
                break
    check("Dataset generation is reproducible", reproducible,
          run.stdout.strip() if run.returncode == 0 else run.stderr.strip())

# Environment capability checks are reported separately, not treated as passed.
mysql_available = shutil.which("mysql") is not None
results.append({
    "test": "MySQL execution",
    "status": "NOT RUN" if not mysql_available else "AVAILABLE - execution requires a configured server",
    "detail": "MySQL client/server is not installed in this environment." if not mysql_available else "Client found; server connection not attempted."
})
results.append({
    "test": "Power BI Desktop rendering",
    "status": "NOT RUN",
    "detail": "Power BI Desktop is not available in this environment; PBIX and screenshots remain pending."
})

passed = sum(x["status"] == "PASS" for x in results)
failed = sum(x["status"] == "FAIL" for x in results)
not_run = sum(x["status"] == "NOT RUN" for x in results)
summary = {
    "project": "Sistema de Gestion y Analisis de Datos Educativos - Colegio Daniel Alcides Carrion",
    "generated_at_utc": datetime.now(timezone.utc).isoformat(),
    "result": "PASS" if failed == 0 else "FAIL",
    "passed": passed,
    "failed": failed,
    "not_run": not_run,
    "principal_records": len(students)+len(enrollments)+len(attendance)+len(marks),
    "counts": {
        "students": len(students), "enrollments": len(enrollments),
        "sections": len(sections), "teachers": len(teachers), "courses": len(courses),
        "assignments": len(assignments), "periods": len(periods), "sessions": len(sessions),
        "attendance": len(attendance), "grades": len(marks)
    },
    "attendance_status_counts": dict(status_counts),
    "tests": results
}
(EVIDENCE / "validation_report.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")

lines = [
    "# Informe de validacion del proyecto",
    "",
    f"**Resultado de controles de datos y estructura:** {summary['result']}",
    f"**Pruebas aprobadas:** {passed}  |  **Fallidas:** {failed}  |  **No ejecutadas:** {not_run}",
    "",
    f"Fecha de ejecucion (UTC): {summary['generated_at_utc']}",
    "",
    "## Volumen comprobado",
    "",
    "| Elemento | Registros |",
    "|---|---:|",
]
for key, label in [
    ("students","Estudiantes"),("enrollments","Matriculas"),("sections","Secciones"),
    ("teachers","Docentes ficticios"),("courses","Cursos"),("assignments","Asignaciones"),
    ("periods","Bimestres"),("sessions","Sesiones"),("attendance","Asistencias"),("grades","Calificaciones")
]:
    lines.append(f"| {label} | {summary['counts'][key]:,} |")
lines += [
    f"| **Registros principales** | **{summary['principal_records']:,}** |",
    "",
    "## Resultado por prueba",
    "",
    "| Prueba | Estado | Detalle |",
    "|---|---|---|"
]
for item in results:
    detail = item["detail"].replace("|","/")
    lines.append(f"| {item['test']} | {item['status']} | {detail} |")
lines += [
    "",
    "## Limites de esta evidencia",
    "",
    "- Las pruebas verifican los CSV, sus relaciones, las cantidades, la reproducibilidad del generador y la estructura de los entregables.",
    "- No se ejecutaron los scripts SQL contra un servidor MySQL porque el entorno de validacion no dispone de cliente/servidor MySQL.",
    "- No se genero ni se valido un archivo PBIX: requiere Power BI Desktop.",
    "- No se ha publicado el repositorio en GitHub. La publicacion se realizara despues de completar las pruebas de MySQL y el informe Power BI.",
    "- Los datos son sinteticos y no corresponden a estudiantes ni docentes reales.",
    ""
]
(EVIDENCE / "validation_report.md").write_text("\n".join(lines), encoding="utf-8")

# Hash manifest for integrity evidence
manifest_lines = []
for p in sorted(ROOT.rglob("*")):
    if p.is_file() and ".git" not in p.parts and p.name != "sha256_manifest.txt":
        manifest_lines.append(f"{digest(p)}  {p.relative_to(ROOT).as_posix()}")
(EVIDENCE / "sha256_manifest.txt").write_text("\n".join(manifest_lines) + "\n", encoding="utf-8")

print(f"RESULT={summary['result']} | PASS={passed} | FAIL={failed} | NOT_RUN={not_run}")
for item in results:
    print(f"{item['status']}: {item['test']} — {item['detail']}")
