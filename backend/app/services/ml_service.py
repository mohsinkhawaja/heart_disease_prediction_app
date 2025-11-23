"""Machine Learning service layer for ECG image analysis using ResNet18 model.

Provides ECG image analysis with 6 cardiac condition classifications:
- Normal sinus rhythm
- Myocardial Infarction (Heart Attack)
- Ventricular Ectopic (PVC)
- Supraventricular Ectopic (PAC)
- Fusion Beat
- Unclassifiable
"""
import os
import json
import logging
from datetime import datetime
from typing import Dict, Any, List, Optional
from PIL import Image

import numpy as np

from app.core.config import settings

# Import the ECG predictor
try:
    from ai_models.ecg_predictor import get_ecg_predictor
    ECG_PREDICTOR_AVAILABLE = True
except ImportError as e:
    logging.warning(f"ECG predictor not available: {e}")
    ECG_PREDICTOR_AVAILABLE = False

logger = logging.getLogger(__name__)


class MLService:
    """Service for ML-based ECG image analysis using ResNet18 model."""

    def __init__(self):
        # Actual class names from trained ResNet18 model (6 classes)
        self.class_names = [
            "Fusion Beat",  # F
            "Myocardial Infarction",  # M
            "Normal",  # N
            "Unclassifiable",  # Q
            "Supraventricular Ectopic",  # S
            "Ventricular Ectopic"  # V
        ]
        self.confidence_threshold = 0.7
        
        # Initialize ECG predictor
        self._predictor = None
        if ECG_PREDICTOR_AVAILABLE:
            try:
                self._predictor = get_ecg_predictor()
                logger.info("ECG predictor initialized successfully")
            except Exception as e:
                logger.error(f"Failed to initialize ECG predictor: {e}")
                self._predictor = None

    async def analyze_ecg(self, processed_data: Dict[str, Any]) -> Dict[str, Any]:
        """
        Analyze ECG image using ResNet18 model.
        
        Args:
            processed_data: Dictionary containing either:
                - 'file_path': path to ECG image file
                - 'image_bytes': raw image bytes
                - 'processed_data': preprocessed image array
        
        Returns:
            Dictionary with prediction results, confidence, details, and recommendations
        """
        try:
            # Check if predictor is available
            if self._predictor is None:
                logger.warning("ECG predictor not available, using fallback")
                return await self._fallback_analysis(processed_data)
            
            # Get image from processed_data
            image_input = None
            
            if 'file_path' in processed_data:
                image_input = processed_data['file_path']
            elif 'image_bytes' in processed_data:
                image_input = processed_data['image_bytes']
            elif 'processed_data' in processed_data:
                # Convert numpy array to PIL Image if needed
                arr = np.array(processed_data['processed_data'])
                if arr.ndim == 4:  # Batch dimension
                    arr = arr[0]
                if arr.ndim == 3 and arr.shape[-1] == 3:
                    # Convert to uint8 if needed
                    if arr.max() <= 1.0:
                        arr = (arr * 255).astype(np.uint8)
                    image_input = Image.fromarray(arr.astype(np.uint8))
                else:
                    logger.warning("Unexpected array shape, using fallback")
                    return await self._fallback_analysis(processed_data)
            else:
                logger.error("No valid image input found in processed_data")
                return await self._fallback_analysis(processed_data)
            
            # Run prediction
            start_time = datetime.utcnow()
            prediction_result = self._predictor.predict(image_input)
            processing_time = (datetime.utcnow() - start_time).total_seconds()
            
            # Get recommendations
            recommendations = self._predictor.get_recommendations(prediction_result)
            
            # Generate detailed analysis
            analysis_details = await self._generate_detailed_analysis_from_prediction(
                prediction_result, 
                processed_data,
                processing_time
            )
            
            # Format response
            return {
                'prediction': prediction_result['prediction'],
                'confidence': prediction_result['confidence'],
                'details': analysis_details,
                'recommendations': recommendations,
                'inference_time': processing_time,
                'model_version': 'ResNet18_ECG_v1.0',
                'timestamp': datetime.utcnow().isoformat(),
                'severity': prediction_result.get('severity', 'unknown'),
                'requires_immediate_attention': prediction_result.get('requires_immediate_attention', False)
            }
            
        except Exception as e:
            logger.error(f"Error in analyze_ecg: {str(e)}", exc_info=True)
            return await self._fallback_analysis(processed_data)
    
    async def _generate_detailed_analysis(
        self,
        predictions: np.ndarray,
        processed_data: Dict[str, Any],
        inference_time: float
    ) -> Dict[str, Any]:
        """Generate detailed analysis from ML predictions"""
        
        try:
            # Get top 3 predictions
            top_indices = np.argsort(predictions)[-3:][::-1]
            top_predictions = []
            
            for idx in top_indices:
                top_predictions.append({
                    "condition": self.class_names[idx],
                    "probability": float(predictions[idx]),
                    "confidence_level": self._get_confidence_level(predictions[idx])
                })
            
            # Analyze prediction distribution
            entropy = -np.sum(predictions * np.log(predictions + 1e-8))
            uncertainty = float(entropy)
            
            # Extract features from processed data
            features = processed_data.get("features", {})
            
            return {
                "top_predictions": top_predictions,
                "uncertainty_score": uncertainty,
                "confidence_distribution": predictions.tolist(),
                "image_quality": await self._assess_image_quality(features),
                "signal_characteristics": await self._analyze_signal_characteristics(features),
                "inference_metrics": {
                    "processing_time": inference_time,
                    "model_confidence": float(np.max(predictions)),
                    "prediction_entropy": uncertainty
                }
            }
            
        except Exception as e:
            logger.error(f"Error generating detailed analysis: {str(e)}")
            return {
                "error": "Could not generate detailed analysis",
                "top_predictions": [],
                "uncertainty_score": 1.0
            }
    
    async def _generate_detailed_analysis_from_prediction(
        self,
        prediction_result: Dict[str, Any],
        processed_data: Dict[str, Any],
        inference_time: float
    ) -> Dict[str, Any]:
        """Generate detailed analysis from ECG predictor results"""
        
        try:
            probabilities = prediction_result.get('probabilities', {})
            
            # Get top 3 predictions
            sorted_probs = sorted(probabilities.items(), key=lambda x: x[1], reverse=True)[:3]
            top_predictions = [
                {
                    "condition": condition,
                    "probability": float(prob),
                    "confidence_level": self._get_confidence_level(prob)
                }
                for condition, prob in sorted_probs
            ]
            
            # Calculate uncertainty (entropy)
            prob_values = np.array(list(probabilities.values()))
            entropy = -np.sum(prob_values * np.log(prob_values + 1e-8))
            
            return {
                "top_predictions": top_predictions,
                "uncertainty_score": float(entropy),
                "confidence_distribution": probabilities,
                "severity": prediction_result.get('severity', 'unknown'),
                "medical_description": prediction_result.get('medical_description', ''),
                "inference_metrics": {
                    "processing_time": inference_time,
                    "model_confidence": prediction_result.get('confidence', 0.0),
                    "prediction_entropy": float(entropy)
                },
                "all_probabilities": prediction_result.get('all_probabilities', [])
            }
            
        except Exception as e:
            logger.error(f"Error generating detailed analysis from prediction: {str(e)}")
            return {
                "error": "Could not generate detailed analysis",
                "top_predictions": [],
                "uncertainty_score": 1.0
            }
    
    async def _generate_recommendations(
        self,
        prediction: str,
        confidence: float,
        details: Dict[str, Any]
    ) -> List[str]:
        """Generate medical recommendations based on analysis (updated for 6 classes)"""
        
        recommendations = []
        
        # Confidence-based recommendations
        if confidence < self.confidence_threshold:
            recommendations.append("Low confidence prediction - consider retaking ECG or consulting a cardiologist")
        
        # Condition-specific recommendations (updated for 6 classes)
        if prediction == "Normal":
            if confidence > 0.9:
                recommendations.append("✅ ECG appears normal - maintain regular heart health monitoring")
            else:
                recommendations.append("ECG likely normal - continue routine monitoring")
        
        elif prediction == "Myocardial Infarction":
            recommendations.extend([
                "🚨 CRITICAL: Possible heart attack detected - seek immediate emergency care",
                "Call emergency services (911) immediately",
                "Do not drive yourself to the hospital",
                "Chew aspirin if not allergic (as advised by emergency services)",
                "This is a life-threatening emergency"
            ])
        
        elif prediction == "Ventricular Ectopic":
            recommendations.extend([
                "⚠️ Premature ventricular contractions detected",
                "Consult a cardiologist as soon as possible",
                "Monitor for symptoms: palpitations, dizziness, chest pain",
                "Avoid caffeine, alcohol, and strenuous exercise until evaluated",
                "May require further cardiac monitoring (Holter monitor)"
            ])
        
        elif prediction == "Supraventricular Ectopic":
            recommendations.extend([
                "Premature atrial contractions detected",
                "Schedule an appointment with your healthcare provider",
                "Monitor for palpitations or irregular heartbeat",
                "Reduce caffeine and stress",
                "Generally not immediately dangerous but requires evaluation"
            ])
        
        elif prediction == "Fusion Beat":
            recommendations.extend([
                "Mixed cardiac activity (fusion beat) detected",
                "Consult with a cardiologist for detailed evaluation",
                "May require further testing (Holter monitor, stress test)",
                "Monitor for symptoms and keep a diary"
            ])
        
        elif prediction == "Unclassifiable":
            recommendations.extend([
                "ECG pattern requires expert cardiologist review",
                "Schedule consultation with a cardiac specialist",
                "Bring this report to your appointment",
                "May need additional diagnostic tests"
            ])
        
        # Uncertainty-based recommendations
        uncertainty = details.get("uncertainty_score", 0)
        if uncertainty > 0.8:
            recommendations.append("⚠️ High uncertainty in prediction - professional medical review strongly recommended")
        
        # General recommendations
        recommendations.extend([
            "",
            "📋 IMPORTANT NOTES:",
            "• This AI analysis is for screening purposes only",
            "• Always consult with a qualified cardiologist for proper diagnosis",
            "• Do not use this as a substitute for professional medical advice",
            "• A certified cardiologist will review this analysis"
        ])
        
        return recommendations
    
    async def _assess_image_quality(self, features: Dict[str, Any]) -> Dict[str, Any]:
        """Assess ECG image quality for analysis reliability"""
        
        try:
            intensity_stats = features.get("intensity_stats", {})
            edge_features = features.get("edge_features", {})
            
            quality_score = 0.0
            issues = []
            
            # Check contrast
            std_intensity = intensity_stats.get("std", 0)
            if std_intensity > 30:
                quality_score += 25
            else:
                issues.append("Low contrast")
            
            # Check brightness
            mean_intensity = intensity_stats.get("mean", 0)
            if 50 <= mean_intensity <= 200:
                quality_score += 25
            else:
                issues.append("Suboptimal brightness")
            
            # Check signal presence
            edge_count = edge_features.get("edge_count", 0)
            if edge_count > 500:
                quality_score += 25
            else:
                issues.append("Weak signal detection")
            
            # Check contour detection
            contour_count = edge_features.get("contour_count", 0)
            if contour_count > 10:
                quality_score += 25
            else:
                issues.append("Few ECG waveforms detected")
            
            return {
                "quality_score": quality_score,
                "is_good_quality": quality_score >= 75,
                "issues": issues,
                "reliability": quality_score / 100.0
            }
            
        except Exception as e:
            return {
                "quality_score": 50.0,
                "is_good_quality": False,
                "issues": ["Quality assessment failed"],
                "reliability": 0.5,
                "error": str(e)
            }
    
    async def _analyze_signal_characteristics(self, features: Dict[str, Any]) -> Dict[str, Any]:
        """Analyze ECG signal characteristics"""
        
        try:
            intensity_stats = features.get("intensity_stats", {})
            edge_features = features.get("edge_features", {})
            
            return {
                "signal_strength": self._calculate_signal_strength(intensity_stats),
                "noise_level": self._estimate_noise_level(intensity_stats),
                "waveform_clarity": self._assess_waveform_clarity(edge_features),
                "baseline_stability": self._assess_baseline_stability(intensity_stats)
            }
            
        except Exception as e:
            return {
                "signal_strength": "unknown",
                "noise_level": "unknown",
                "waveform_clarity": "unknown",
                "baseline_stability": "unknown",
                "error": str(e)
            }
    
    def _calculate_signal_strength(self, intensity_stats: Dict[str, Any]) -> str:
        """Calculate signal strength based on intensity statistics"""
        std_val = intensity_stats.get("std", 0)
        
        if std_val > 40:
            return "strong"
        elif std_val > 20:
            return "moderate"
        else:
            return "weak"
    
    def _estimate_noise_level(self, intensity_stats: Dict[str, Any]) -> str:
        """Estimate noise level in the ECG signal"""
        range_val = intensity_stats.get("max", 255) - intensity_stats.get("min", 0)
        
        if range_val > 200:
            return "high"
        elif range_val > 100:
            return "moderate"
        else:
            return "low"
    
    def _assess_waveform_clarity(self, edge_features: Dict[str, Any]) -> str:
        """Assess ECG waveform clarity"""
        contour_count = edge_features.get("contour_count", 0)
        
        if contour_count > 50:
            return "excellent"
        elif contour_count > 20:
            return "good"
        elif contour_count > 5:
            return "fair"
        else:
            return "poor"
    
    def _assess_baseline_stability(self, intensity_stats: Dict[str, Any]) -> str:
        """Assess ECG baseline stability"""
        mean_val = intensity_stats.get("mean", 0)
        
        if 80 <= mean_val <= 180:
            return "stable"
        else:
            return "unstable"
    
    def _get_confidence_level(self, probability: float) -> str:
        """Convert probability to confidence level"""
        if probability >= 0.9:
            return "very_high"
        elif probability >= 0.7:
            return "high"
        elif probability >= 0.5:
            return "moderate"
        elif probability >= 0.3:
            return "low"
        else:
            return "very_low"
    
    async def _fallback_analysis(self, processed_data: Dict[str, Any]) -> Dict[str, Any]:
        """Fallback analysis when ML model is not available"""
        
        logger.warning("Using fallback analysis - ML model not available")
        
        # Simple rule-based analysis based on image features
        features = processed_data.get("features", {})
        intensity_stats = features.get("intensity_stats", {})
        
        # Basic heuristic analysis
        std_intensity = intensity_stats.get("std", 0)
        mean_intensity = intensity_stats.get("mean", 0)
        
        if std_intensity < 10:
            prediction = "Poor Signal Quality"
            confidence = 0.3
        elif 50 <= mean_intensity <= 200 and std_intensity > 20:
            prediction = "Normal"
            confidence = 0.6
        else:
            prediction = "Abnormal"
            confidence = 0.4
        
        return {
            "prediction": prediction,
            "confidence": confidence,
            "details": {
                "fallback_mode": True,
                "message": "ML model not available - using basic analysis",
                "image_stats": intensity_stats
            },
            "recommendations": [
                "ML model analysis not available - this is a basic assessment only",
                "Please consult with a medical professional for accurate diagnosis",
                "Consider uploading a higher quality ECG image"
            ],
            "inference_time": 0.1,
            "model_version": "fallback",
            "timestamp": datetime.utcnow().isoformat()
        }

    # -------- New utility methods ---------
    def system_status(self) -> Dict[str, Any]:
        """Expose current multi-model load / metadata status (no async work)."""
        try:
            return self._inference.model_status()
        except Exception as e:  # pragma: no cover - defensive
            return {"error": str(e)}

