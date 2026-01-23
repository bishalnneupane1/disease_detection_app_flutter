"""
ML Training Script for Crop Disease Detection
Transfer learning with MobileNetV2 on PlantVillage dataset
"""

import os
import numpy as np
import tensorflow as tf
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.layers import Dense, GlobalAveragePooling2D, Dropout
from tensorflow.keras.models import Model
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.callbacks import ModelCheckpoint, EarlyStopping, ReduceLROnPlateau
import matplotlib.pyplot as plt


# Configuration
CONFIG = {
    'image_size': (224, 224),
    'batch_size': 32,
    'epochs': 50,
    'learning_rate': 0.001,
    'num_classes': 38,  # PlantVillage classes
    'dataset_path': './datasets/PlantVillage',
    'model_save_path': '../backend/trained_models/',
}


def create_model(num_classes: int) -> Model:
    """Create MobileNetV2 model with custom classification head."""
    
    # Load MobileNetV2 base (pretrained on ImageNet)
    base_model = MobileNetV2(
        weights='imagenet',
        include_top=False,
        input_shape=(224, 224, 3)
    )
    
    # Freeze base layers
    for layer in base_model.layers:
        layer.trainable = False
    
    # Add custom classification head
    x = base_model.output
    x = GlobalAveragePooling2D()(x)
    x = Dense(512, activation='relu')(x)
    x = Dropout(0.5)(x)
    x = Dense(256, activation='relu')(x)
    x = Dropout(0.3)(x)
    predictions = Dense(num_classes, activation='softmax')(x)
    
    model = Model(inputs=base_model.input, outputs=predictions)
    
    return model


def create_data_generators(dataset_path: str, image_size: tuple, batch_size: int):
    """Create training and validation data generators with augmentation."""
    
    # Training data augmentation
    train_datagen = ImageDataGenerator(
        rescale=1./255,
        rotation_range=40,
        width_shift_range=0.2,
        height_shift_range=0.2,
        shear_range=0.2,
        zoom_range=0.2,
        horizontal_flip=True,
        fill_mode='nearest',
        validation_split=0.2
    )
    
    # Training generator
    train_generator = train_datagen.flow_from_directory(
        dataset_path,
        target_size=image_size,
        batch_size=batch_size,
        class_mode='categorical',
        subset='training'
    )
    
    # Validation generator (no augmentation)
    val_generator = train_datagen.flow_from_directory(
        dataset_path,
        target_size=image_size,
        batch_size=batch_size,
        class_mode='categorical',
        subset='validation'
    )
    
    return train_generator, val_generator


def train_model():
    """Main training function."""
    
    print("=" * 60)
    print("Crop Disease Detection - Model Training")
    print("=" * 60)
    
    # Check if dataset exists
    if not os.path.exists(CONFIG['dataset_path']):
        print(f"\n⚠️  Dataset not found at {CONFIG['dataset_path']}")
        print("\nTo download PlantVillage dataset:")
        print("1. Visit: https://www.kaggle.com/datasets/emmarex/plantdisease")
        print("2. Download and extract to: ./datasets/PlantVillage/")
        print("3. Organize by class folders")
        return
    
    # Create model
    print("\n📦 Creating MobileNetV2 model...")
    model = create_model(CONFIG['num_classes'])
    
    # Compile model
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=CONFIG['learning_rate']),
        loss='categorical_crossentropy',
        metrics=['accuracy']
    )
    
    print(f"\n📊 Model Summary:")
    model.summary()
    
    # Create data generators
    print("\n📁 Loading dataset...")
    train_gen, val_gen = create_data_generators(
        CONFIG['dataset_path'],
        CONFIG['image_size'],
        CONFIG['batch_size']
    )
    
    print(f"Training samples: {train_gen.samples}")
    print(f"Validation samples: {val_gen.samples}")
    print(f"Classes: {len(train_gen.class_indices)}")
    
    # Save class labels
    class_labels = {v: k for k, v in train_gen.class_indices.items()}
    with open(os.path.join(CONFIG['model_save_path'], 'disease_labels.txt'), 'w') as f:
        for idx in sorted(class_labels.keys()):
            f.write(f"{class_labels[idx]}\n")
    
    # Callbacks
    os.makedirs(CONFIG['model_save_path'], exist_ok=True)
    
    callbacks = [
        ModelCheckpoint(
            filepath=os.path.join(CONFIG['model_save_path'], 'crop_disease_model.h5'),
            monitor='val_accuracy',
            save_best_only=True,
            verbose=1
        ),
        EarlyStopping(
            monitor='val_loss',
            patience=10,
            restore_best_weights=True
        ),
        ReduceLROnPlateau(
            monitor='val_loss',
            factor=0.2,
            patience=5,
            min_lr=1e-7
        )
    ]
    
    # Train
    print("\n🚀 Starting training...")
    history = model.fit(
        train_gen,
        epochs=CONFIG['epochs'],
        validation_data=val_gen,
        callbacks=callbacks
    )
    
    # Plot training history
    plot_training_history(history)
    
    # Fine-tuning: Unfreeze top layers of base model
    print("\n🔧 Fine-tuning: Unfreezing top layers...")
    base_model = model.layers[0]
    for layer in base_model.layers[-30:]:
        layer.trainable = True
    
    # Recompile with lower learning rate
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=CONFIG['learning_rate'] / 10),
        loss='categorical_crossentropy',
        metrics=['accuracy']
    )
    
    # Continue training
    history_fine = model.fit(
        train_gen,
        epochs=20,
        validation_data=val_gen,
        callbacks=callbacks
    )
    
    # Save final model
    model.save(os.path.join(CONFIG['model_save_path'], 'crop_disease_model_final.h5'))
    
    # Convert to TFLite
    convert_to_tflite(model)
    
    print("\n✅ Training complete!")
    print(f"Model saved to: {CONFIG['model_save_path']}")


def convert_to_tflite(model):
    """Convert Keras model to TensorFlow Lite for mobile deployment."""
    
    print("\n📱 Converting to TensorFlow Lite...")
    
    # Convert to TFLite
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    
    # Quantization for smaller model size
    converter.target_spec.supported_types = [tf.float16]
    
    tflite_model = converter.convert()
    
    # Save TFLite model
    tflite_path = os.path.join(CONFIG['model_save_path'], 'crop_disease_model.tflite')
    with open(tflite_path, 'wb') as f:
        f.write(tflite_model)
    
    print(f"TFLite model saved to: {tflite_path}")
    print(f"Model size: {len(tflite_model) / 1024 / 1024:.2f} MB")


def plot_training_history(history):
    """Plot training and validation accuracy/loss."""
    
    fig, axes = plt.subplots(1, 2, figsize=(14, 5))
    
    # Accuracy
    axes[0].plot(history.history['accuracy'], label='Train')
    axes[0].plot(history.history['val_accuracy'], label='Validation')
    axes[0].set_title('Model Accuracy')
    axes[0].set_xlabel('Epoch')
    axes[0].set_ylabel('Accuracy')
    axes[0].legend()
    axes[0].grid(True)
    
    # Loss
    axes[1].plot(history.history['loss'], label='Train')
    axes[1].plot(history.history['val_loss'], label='Validation')
    axes[1].set_title('Model Loss')
    axes[1].set_xlabel('Epoch')
    axes[1].set_ylabel('Loss')
    axes[1].legend()
    axes[1].grid(True)
    
    plt.tight_layout()
    plt.savefig(os.path.join(CONFIG['model_save_path'], 'training_history.png'))
    plt.show()


if __name__ == "__main__":
    train_model()
