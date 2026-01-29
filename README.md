# Sistema de Predicción de Riesgo Cardíaco (IA Distribuida)

**Autor:** Jazmany Sumi  
**Carrera:** Tecnologías de la Información (8vo Semestre)  
**Materia:** Inteligencia Artificial  
**Universidad:** ULEAM

![Status](https://img.shields.io/badge/Status-Finalizado-success) ![Stack](https://img.shields.io/badge/Stack-Flutter%20|%20Flask%20|%20PostgreSQL-blue)

---

## 📖 Descripción del Proyecto
Este sistema implementa una arquitectura **Cliente-Servidor Distribuida** para predecir la probabilidad de enfermedad cardíaca en pacientes. Utiliza un modelo de Machine Learning (`RandomForest`) alojado en un servidor Python, el cual es consumido por una aplicación móvil desarrollada en Flutter.

### 🎯 Objetivos Cumplidos (Requisitos del Examen)
* ✅ **Arquitectura Cliente-Servidor:** Comunicación vía HTTP REST (JSON).
* ✅ **Backend IA:** API en Flask que carga el modelo y procesa predicciones.
* ✅ **Persistencia:** Base de datos **PostgreSQL** para historial de consultas.
* ✅ **App Móvil:** Interfaz en Flutter (Android) con validación de formularios.
* ✅ **Documentación:** Instrucciones claras de despliegue y script SQL.

---

## 🏗️ Arquitectura del Sistema

El proyecto está modularizado en tres componentes independientes:

```bash
examen-ia-jazmany/
├── backend/                # SERVIDOR (Cerebro)
│   ├── app.py              # API Flask (Endpoints)
│   ├── train_model.py      # Script de entrenamiento de IA
│   ├── modelo_corazon.pkl  # Modelo serializado (Random Forest)
│   └── Heart_Disease_Prediction.csv # Dataset fuente
│
├── mobile_app/             # CLIENTE (Interfaz)
│   └── heart_app/          # Código fuente Flutter
│       └── lib/main.dart   # Lógica de la App
│
└── database/               # DATOS (Persistencia)
    └── schema.sql          # Script de creación de BD y Tablas
