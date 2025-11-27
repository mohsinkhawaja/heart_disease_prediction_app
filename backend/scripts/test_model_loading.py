import sys
import os
import torch
from PIL import Image
import numpy as np

# Add backend directory to path
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

try:
    from ai_models.ecg_predictor import get_ecg_predictor
    print("Successfully imported get_ecg_predictor")
except ImportError as e:
    print(f"Failed to import get_ecg_predictor: {e}")
    sys.exit(1)

def test_model():
    print("Attempting to load model...")
    try:
        predictor = get_ecg_predictor()
        print("✅ Model loaded successfully!")
        print(f"Number of classes: {predictor.num_classes}")
        print(f"Class names: {predictor.CLASS_NAMES}")
        
        # Create a dummy image (white background with some black lines)
        img = Image.new('RGB', (224, 224), color='white')
        # Add some "signal"
        pixels = img.load()
        for x in range(224):
            y = int(112 + 50 * np.sin(x/10))
            if 0 <= y < 224:
                pixels[x, y] = (0, 0, 0)
        
        print("\nRunning inference on dummy image...")
        result = predictor.predict(img)
        print("✅ Inference successful!")
        print(f"Prediction: {result['prediction']}")
        print(f"Confidence: {result['confidence']:.2%}")
        print(f"All probabilities: {result['probabilities']}")
        
    except Exception as e:
        print(f"\n❌ Error: {e}")
        import traceback
        print("\nFull traceback:")
        traceback.print_exc()

if __name__ == "__main__":
    test_model()
