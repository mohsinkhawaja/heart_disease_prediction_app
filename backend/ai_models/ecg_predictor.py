"""
Simple ECG Image Predictor using ResNet18 PyTorch Model
Supports 6 cardiac conditions from MIT-BIH arrhythmia dataset
"""
import os
import logging
from typing import Dict, Any, Union
from PIL import Image
import io

import torch
import torch.nn as nn
from torchvision import models, transforms
import numpy as np

logger = logging.getLogger(__name__)


class ECGPredictor:
    """ECG Image Predictor using trained ResNet18 model"""
    
    # Class mapping based on MIT-BIH arrhythmia dataset
    CLASS_NAMES = {
        0: "Fusion Beat",  # F - Fusion of ventricular and normal beat
        1: "Myocardial Infarction",  # M - Heart attack
        2: "Normal",  # N - Normal sinus rhythm
        3: "Unclassifiable",  # Q - Unclassifiable beat
        4: "Supraventricular Ectopic",  # S - Premature atrial contraction
        5: "Ventricular Ectopic"  # V - Premature ventricular contraction
    }
    
    # Medical descriptions for each condition
    MEDICAL_DESCRIPTIONS = {
        "Normal": "Normal sinus rhythm with no abnormalities detected",
        "Myocardial Infarction": "Heart attack - Critical condition requiring immediate medical attention",
        "Ventricular Ectopic": "Premature ventricular contraction - Abnormal heartbeat originating from ventricles",
        "Supraventricular Ectopic": "Premature atrial contraction - Early heartbeat from upper chambers",
        "Fusion Beat": "Fusion of ventricular and normal beat - Mixed cardiac activity",
        "Unclassifiable": "Unclassifiable beat pattern - Requires expert cardiologist review"
    }
    
    def __init__(self, model_path: str, device: str = None):
        """
        Initialize ECG Predictor
        
        Args:
            model_path: Path to the trained ResNet18 model (.pth file)
            device: Device to run inference on ('cuda' or 'cpu')
        """
        self.model_path = model_path
        self.device = torch.device(device if device else ('cuda' if torch.cuda.is_available() else 'cpu'))
        self.num_classes = len(self.CLASS_NAMES)
        
        # Image preprocessing (matching training configuration)
        self.transform = transforms.Compose([
            transforms.Resize((224, 224)),
            transforms.Grayscale(num_output_channels=1),
            transforms.Lambda(lambda x: x.convert("RGB")),
            transforms.ToTensor(),
            transforms.Normalize(mean=[0.5, 0.5, 0.5], std=[0.5, 0.5, 0.5])
        ])
        
        self.model = None
        self._load_model()
    
    def _load_model(self):
        """Load the trained ResNet18 model"""
        try:
            logger.info(f"Loading ECG model from {self.model_path}")
            
            # Create model architecture
            self.model = models.resnet18(pretrained=False)
            self.model.fc = nn.Linear(self.model.fc.in_features, self.num_classes)
            
            # Load trained weights
            state_dict = torch.load(self.model_path, map_location=self.device)
            self.model.load_state_dict(state_dict)
            
            # Move to device and set to evaluation mode
            self.model = self.model.to(self.device)
            self.model.eval()
            
            logger.info(f"Model loaded successfully on {self.device}")
            
        except Exception as e:
            logger.error(f"Failed to load model: {str(e)}")
            raise RuntimeError(f"Model loading failed: {str(e)}")
    
    def _preprocess_image(self, image: Union[str, bytes, Image.Image]) -> torch.Tensor:
        """
        Preprocess image for model inference
        
        Args:
            image: Image path, bytes, or PIL Image
            
        Returns:
            Preprocessed tensor ready for model
        """
        try:
            # Convert to PIL Image if needed
            if isinstance(image, (bytes, bytearray)):
                image = Image.open(io.BytesIO(image))
            elif isinstance(image, str):
                image = Image.open(image)
            elif not isinstance(image, Image.Image):
                raise ValueError(f"Unsupported image type: {type(image)}")
            
            # Apply transformations
            tensor = self.transform(image)
            
            # Add batch dimension
            tensor = tensor.unsqueeze(0)
            
            return tensor
            
        except Exception as e:
            logger.error(f"Image preprocessing failed: {str(e)}")
            raise ValueError(f"Failed to preprocess image: {str(e)}")
    
    def predict(self, image: Union[str, bytes, Image.Image]) -> Dict[str, Any]:
        """
        Predict cardiac condition from ECG image
        
        Args:
            image: ECG image (file path, bytes, or PIL Image)
            
        Returns:
            Dictionary containing prediction results:
            {
                'prediction': str,  # Predicted class name
                'confidence': float,  # Confidence score (0-1)
                'class_index': int,  # Predicted class index
                'probabilities': dict,  # All class probabilities
                'medical_description': str,  # Medical description
                'severity': str,  # Severity level (normal, mild, moderate, severe, critical)
                'requires_immediate_attention': bool
            }
        """
        try:
            # Preprocess image
            tensor = self._preprocess_image(image)
            tensor = tensor.to(self.device)
            
            # Run inference
            with torch.no_grad():
                outputs = self.model(tensor)
                probabilities = torch.softmax(outputs, dim=1)
                confidence, predicted_idx = torch.max(probabilities, 1)
            
            # Get prediction details
            predicted_idx = predicted_idx.item()
            confidence = confidence.item()
            predicted_class = self.CLASS_NAMES[predicted_idx]
            
            # Get all class probabilities
            all_probs = probabilities[0].cpu().numpy()
            prob_dict = {self.CLASS_NAMES[i]: float(all_probs[i]) for i in range(self.num_classes)}
            
            # Determine severity and urgency
            severity, requires_attention = self._assess_severity(predicted_class, confidence)
            
            result = {
                'prediction': predicted_class,
                'confidence': float(confidence),
                'class_index': predicted_idx,
                'probabilities': prob_dict,
                'medical_description': self.MEDICAL_DESCRIPTIONS.get(predicted_class, "Unknown condition"),
                'severity': severity,
                'requires_immediate_attention': requires_attention,
                'all_probabilities': all_probs.tolist()
            }
            
            logger.info(f"Prediction: {predicted_class} (confidence: {confidence:.2%})")
            return result
            
        except Exception as e:
            logger.error(f"Prediction failed: {str(e)}")
            raise RuntimeError(f"ECG prediction failed: {str(e)}")
    
    def _assess_severity(self, condition: str, confidence: float) -> tuple:
        """
        Assess severity and urgency of the condition
        
        Returns:
            (severity_level, requires_immediate_attention)
        """
        # Critical conditions requiring immediate attention
        if condition == "Myocardial Infarction" and confidence > 0.7:
            return "critical", True
        
        if condition == "Ventricular Ectopic" and confidence > 0.8:
            return "severe", True
        
        # Moderate conditions requiring medical review
        if condition in ["Supraventricular Ectopic", "Fusion Beat"] and confidence > 0.7:
            return "moderate", False
        
        # Unclassifiable requires expert review
        if condition == "Unclassifiable":
            return "moderate", False
        
        # Normal condition
        if condition == "Normal" and confidence > 0.8:
            return "normal", False
        
        # Low confidence predictions
        if confidence < 0.6:
            return "uncertain", False
        
        return "mild", False
    
    def get_recommendations(self, prediction_result: Dict[str, Any]) -> list:
        """
        Generate medical recommendations based on prediction
        
        Args:
            prediction_result: Result from predict() method
            
        Returns:
            List of recommendation strings
        """
        recommendations = []
        condition = prediction_result['prediction']
        confidence = prediction_result['confidence']
        severity = prediction_result['severity']
        
        # Condition-specific recommendations
        if condition == "Myocardial Infarction":
            recommendations.extend([
                "🚨 CRITICAL: Possible heart attack detected",
                "Seek immediate emergency medical attention",
                "Call emergency services (911) immediately",
                "Do not drive yourself to the hospital",
                "Chew aspirin if not allergic (as advised by emergency services)"
            ])
        
        elif condition == "Ventricular Ectopic":
            recommendations.extend([
                "⚠️ Abnormal ventricular rhythm detected",
                "Consult a cardiologist as soon as possible",
                "Monitor for symptoms: palpitations, dizziness, chest pain",
                "Avoid caffeine, alcohol, and strenuous exercise until evaluated",
                "Keep a log of symptoms and when they occur"
            ])
        
        elif condition == "Supraventricular Ectopic":
            recommendations.extend([
                "Premature atrial contractions detected",
                "Schedule an appointment with your healthcare provider",
                "Monitor for palpitations or irregular heartbeat",
                "Reduce caffeine and stress",
                "Generally not immediately dangerous but requires evaluation"
            ])
        
        elif condition == "Fusion Beat":
            recommendations.extend([
                "Mixed cardiac activity detected",
                "Consult with a cardiologist for detailed evaluation",
                "May require further testing (Holter monitor, stress test)",
                "Monitor for symptoms and keep a diary"
            ])
        
        elif condition == "Unclassifiable":
            recommendations.extend([
                "ECG pattern requires expert cardiologist review",
                "Schedule consultation with a cardiac specialist",
                "Bring this report to your appointment",
                "May need additional diagnostic tests"
            ])
        
        elif condition == "Normal":
            recommendations.extend([
                "✅ Normal cardiac rhythm detected",
                "Continue regular heart health monitoring",
                "Maintain a healthy lifestyle",
                "Schedule routine checkups as recommended by your doctor"
            ])
        
        # Confidence-based recommendations
        if confidence < 0.7:
            recommendations.append("⚠️ Lower confidence prediction - professional review strongly recommended")
        
        # General recommendations
        recommendations.extend([
            "",
            "📋 IMPORTANT NOTES:",
            "• This AI analysis is for screening purposes only",
            "• Always consult with a qualified cardiologist for proper diagnosis",
            "• Do not use this as a substitute for professional medical advice",
            "• A doctor will review this analysis and provide final diagnosis"
        ])
        
        return recommendations


# Singleton instance
_predictor_instance = None


def get_ecg_predictor(model_path: str = None) -> ECGPredictor:
    """
    Get singleton ECG predictor instance
    
    Args:
        model_path: Path to model file (required on first call)
        
    Returns:
        ECGPredictor instance
    """
    global _predictor_instance
    
    if _predictor_instance is None:
        if model_path is None:
            # Default model path
            model_path = os.path.join(
                os.path.dirname(__file__),
                "ecg_image_model",
                "resnet18_ecg_finetuned_simple.pth"
            )
        
        _predictor_instance = ECGPredictor(model_path)
    
    return _predictor_instance
