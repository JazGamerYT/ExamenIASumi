import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.preprocessing import LabelEncoder
import joblib

# 1. Cargar el dataset [cite: 68]
df = pd.read_csv('Heart_Disease_Prediction.csv')

# 2. Preprocesamiento
# Convertir la columna objetivo 'Heart Disease' a números (Presence=1, Absence=0)
le = LabelEncoder()
df['Heart Disease'] = le.fit_transform(df['Heart Disease'])

# Separar características (X) y objetivo (y)
X = df.drop('Heart Disease', axis=1)
y = df['Heart Disease']

# 3. Entrenar el modelo
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
model = RandomForestClassifier(n_estimators=100, random_state=42)
model.fit(X_train, y_train)

# 4. Guardar el modelo y el encoder
joblib.dump(model, 'modelo_corazon.pkl')
print("Modelo entrenado y guardado como 'modelo_corazon.pkl'")
print(f"Precisión del modelo: {model.score(X_test, y_test):.2f}")