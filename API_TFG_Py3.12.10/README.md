API_TFG_PY3.12.10/
│
├── app/                     # Carpeta principal de la app
│   │
│   ├── main.py             # Punto de entrada de FastAPI
│   │
│   ├── core/               # Configuración global
│   │   ├── config.py       # Variables entorno
│   │   └── security.py     # JWT, hashing, auth
│   │
│   ├── db/
│   │   ├── database.py     # conexión a la base de datos
│   │   └── models.py       # modelos SQLAlchemy
│   │
│   ├── schemas/
│   │   └── schemas.py      # Pydantic
│   │
│   ├── crud/
│   │   ├── user.py
│   │   └── task.py
│   │
│   ├── api/
│   │   └── routes/
│   │       ├── auth.py
│   │       └── tasks.py
│
├── tests/                  # tests
│
├── .env                    
├── requirements.txt
├── README.md
└── venv/

CREAR ENTORNO VIRTUAL:

-> cd c:\Users\accPc\Desktop\TFG_APP\API_TFG_Py3.12.10
    
    - Ejecutar el siguiente comando: python -m venv venv 

ACTIVAR ENTORNO PYTHON:

-> cd c:\Users\accPc\Desktop\TFG_APP\API_TFG_Py3.12.10
>> .\venv\Scripts\Activate.ps1

INSTALACIÓN DEPENDENCIAS:

-> pip install -r requirements.txt

ENCENDER API:

-> python -m uvicorn app.main:app --reload

DEPENDENCIAS MYSQL:

Si `DATABASE_URL` apunta a MySQL con `mysql+pymysql://...`, el entorno necesita
`PyMySQL` y `cryptography`. Si falta `cryptography`, FastAPI puede fallar al
arrancar con un error parecido a:

`RuntimeError: 'cryptography' package is required for sha256_password or caching_sha2_password auth methods`

Además, al iniciar la API se intentará crear automáticamente la base de datos
indicada en `DATABASE_URL` si no existe todavía. El usuario configurado en MySQL
debe tener permisos para `CREATE DATABASE`.



