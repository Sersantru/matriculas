# Imagen base optimizada de NVIDIA Jetson
# ANTES: 
# FROM dustynv/onnxruntime:r35.3.1
# AHORA:
# FROM dustynv/pytorch:r35.3.1
# Para Jetson Xavier NX (JetPack 5.0.2)
# PROBAMOS CON ESTA IMAGEN
# FROM nvcr.io/nvidia/l4t-pytorch:r35.3.1-py3

# Esta es una imagen de Dustin Franklin, pre-configurada con PyTorch y CUDA
# FROM dustynv/pytorch:r35.4.1

# Esta es una imagen de Dustin Franklin, pre-configurada con PyTorch y CUDA
FROM dustynv/pytorch:2.1-r35.3.1 


# Evitar buffers de Python
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Copiamos solo los requirements de alto nivel (lo que no viene en la imagen)
COPY requirements_base.txt .
COPY requirements_proyecto.txt .
COPY requirements_IA.txt .
COPY torchvision-0.16.1-cp38-cp38-linux_aarch64.whl .

# EL TRUCO MAESTRO: Bloqueamos las versiones de PyTorch de la GPU para que pip no las toque
# RUN pip3 freeze | grep -E "torch|torchvision" > /tmp/constraints.txt


# Instalamos solo dependencias externas, NO instalamos opencv-python aquí
RUN pip3 install --no-cache-dir --upgrade pip && \
    # pip3 install --no-cache-dir -c /tmp/constraints.txt -r requirements.txt && \
    pip3 install --no-cache-dir torchvision-0.16.1-cp38-cp38-linux_aarch64.whl --no-deps && \
    pip3 install --no-cache-dir -r requirements_base.txt -r requirements_proyecto.txt && \
    pip3 install --no-cache-dir -r requirements_IA.txt --no-deps
    # pip3 install --no-cache-dir ultralytics easyocr --no-deps
    
# 6. Copiamos tu script de hilos y el modelo .pt
COPY Inferencia_Yolo.py .
COPY modelo-detector-matricula.pt .
COPY templates/ templates/

# 7. Exponemos el puerto de tu Flask
EXPOSE 8181

# 8. Arrancamos el script
CMD ["python3", "Inferencia_Yolo.py"]