"""Comprueba el acceso de lectura a ATUS 2025 y, opcionalmente, inicia la app."""
import argparse
import getpass
import os
from pathlib import Path
import subprocess
import sys
import warnings

from pymongo import MongoClient
from pymongo.errors import PyMongoError

BASE_DIR = Path(__file__).resolve().parent
DB = "bdpcd_atus"
EXPECTED = {
    "accidentes_2025": 379643,
    "catalogo_entidades": 32,
    "catalogo_municipios": 2478,
}


def obtener_uri():
    uri = os.environ.get("MONGODB_URI", "").strip()
    if not uri:
        print("Introduce la URI de MongoDB proporcionada de forma privada.")
        print("Por seguridad, los caracteres no se mostrarán al pegarla.")
        with warnings.catch_warnings():
            warnings.simplefilter("error", getpass.GetPassWarning)
            uri = getpass.getpass("MONGODB_URI: ").strip()
    if not uri.startswith(("mongodb://", "mongodb+srv://")):
        raise ValueError("Formato de URI incorrecto.")
    return uri


def verificar(uri):
    """Solo ping, conteos y una agregación de lectura; nunca escribe datos."""
    with MongoClient(uri, serverSelectionTimeoutMS=15000,
                     connectTimeoutMS=15000, socketTimeoutMS=60000) as client:
        client.admin.command("ping")
        print("CONEXIÓN A MONGODB: OK")
        print(f"Base de datos: {DB}")
        db = client[DB]
        counts = {}
        for name, expected in EXPECTED.items():
            n = db[name].count_documents({})
            counts[name] = n
            print(f"{name}: {n:,} documentos")
            if n != expected:
                print(f"  AVISO: el conteo documentado era {expected:,}.")
        if not all(counts.values()):
            print("ERROR: falta información en una o más colecciones.")
            return False
        sample = list(db["accidentes_2025"].aggregate([
            {"$limit": 1},
            {"$group": {"_id": None, "total": {"$sum": 1}}},
        ]))
        if not sample or sample[0]["total"] != 1:
            print("ERROR: no se pudo confirmar la consulta de agregación.")
            return False
        print("Consulta de agregación: OK")
    files = ["entidades.geojson"] + [
        f"municipios_{i:02d}.geojson" for i in range(1, 33)
    ]
    missing = [name for name in files
               if not (BASE_DIR / "data" / "geografia" / name).is_file()]
    if missing:
        print("ERROR: faltan archivos cartográficos:", ", ".join(missing))
        return False
    print("Cartografía local: 33/33 archivos presentes.")
    print("VERIFICACIÓN COMPLETADA. No se modificó la base de datos.")
    return True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--iniciar", action="store_true", help="Inicia Streamlit tras verificar.")
    mode.add_argument("--consultas", action="store_true", help="Ejecuta consultas_atus.py tras verificar.")
    args = parser.parse_args()
    try:
        uri = obtener_uri()
        if not verificar(uri):
            return 1
        if args.iniciar or args.consultas:
            # La URI se hereda solo como variable de entorno; nunca va en el comando.
            env = os.environ.copy()
            env["MONGODB_URI"] = uri
            cmd = ([sys.executable, "-m", "streamlit", "run", "app.py"]
                   if args.iniciar else [sys.executable, "consultas_atus.py"])
            return subprocess.run(cmd, cwd=BASE_DIR, env=env, check=False).returncode
        return 0
    except (PyMongoError, ValueError, OSError, getpass.GetPassWarning) as exc:
        # Evita imprimir mensajes de excepciones que pudieran contener la URI.
        print(f"ERROR: {type(exc).__name__}. No se completó la verificación o el inicio.")
        print("Revisa URI, credenciales, acceso de lectura, DNS, IP autorizada y dependencias.")
        return 1
    except (KeyboardInterrupt, EOFError):
        print("\nOperación cancelada.")
        return 1


if __name__ == "__main__":
    sys.exit(main())
