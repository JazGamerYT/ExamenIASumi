from flask import Flask, request, jsonify
from flask_cors import CORS
import joblib
import pandas as pd
import psycopg2
import json
from datetime import datetime

app = Flask(__name__)
CORS(app) # Permite peticiones desde Flutter

# Cargar el modelo entrenado [cite: 22]
model = joblib.load('modelo_corazon.pkl')

# Configuración de BD (CAMBIA ESTOS DATOS POR LOS TUYOS)
DB_CONFIG = {
    'dbname': 'heart_disease_db',
    'user': 'postgres',
    'password': 'tu_password', 
    'host': 'localhost',
    'port': '5432'
}

def get_db_connection():
    return psycopg2.connect(**DB_CONFIG)

# Endpoint 1: Predecir 
@app.route('/predict', methods=['POST'])
def predict():
    try:
        data = request.json
        # Extraer características en el orden correcto del CSV
        features = [
            data['age'], data['sex'], data['chest_pain_type'], data['bp'], 
            data['cholesterol'], data['fbs_over_120'], data['ekg_results'], 
            data['max_hr'], data['exercise_angina'], data['st_depression'], 
            data['slope_of_st'], data['number_of_vessels_fluro'], data['thallium']
        ]
        
        # Realizar predicción
        prediction_val = model.predict([features])[0]
        resultado = "Presencia" if prediction_val == 1 else "Ausencia"

        # Guardar en PostgreSQL 
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO historial_predicciones (datos_entrada, resultado_prediccion) VALUES (%s, %s)",
            (json.dumps(data), resultado)
        )
        conn.commit()
        cur.close()
        conn.close()

        return jsonify({'prediccion': resultado})

    except Exception as e:
        return jsonify({'error': str(e)}), 500



# Endpoint 2: Historial (Últimos 10)
@app.route('/history', methods=['GET'])
def history():
    conn = get_db_connection()
    cur = conn.cursor()
    # Aquí fallaba antes porque la tabla no existía
    cur.execute("SELECT * FROM historial_predicciones ORDER BY fecha_hora DESC LIMIT 10")
    rows = cur.fetchall()
    cur.close()
    conn.close()

    historial = []
    for row in rows:
        historial.append({
            'id': row[0],
            'fecha': row[1],
            'datos': row[2],
            'resultado': row[3]
        })
    return jsonify(historial)

# --- FUNCIÓN NUEVA: CREAR TABLA AUTOMÁTICAMENTE ---
def inicializar_base_de_datos():
    """Crea la tabla si no existe al arrancar la app"""
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("""
            CREATE TABLE IF NOT EXISTS historial_predicciones (
                id SERIAL PRIMARY KEY,
                fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                datos_entrada JSONB,
                resultado_prediccion VARCHAR(50)
            );
        """)
        conn.commit()
        cur.close()
        conn.close()
        print("✅ Base de datos verificada: Tabla 'historial_predicciones' lista.")
    except Exception as e:
        print(f"❌ Error inicializando la BD: {e}")

if __name__ == '__main__':
    # Ejecutamos la creación de tabla ANTES de iniciar el servidor
    inicializar_base_de_datos()
    
    # Iniciar servidor
    app.run(host='0.0.0.0', port=5000, debug=True)