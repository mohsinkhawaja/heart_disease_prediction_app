"""Machine Learning service layer for ECG & related medical model inference.

Refactored to support multi-model usage via the unified inference facade
(`ai_models.inference.multi_model_inference`). Existing public method
`analyze_ecg` preserved for backward compatibility (image-based ECG).
"""
import os
import json
import logging
from datetime import datetime
from typing import Dict, Any, List, Optional

import numpy as np

from app.core.config import settings
from ai_models.inference.multi_model_inference import get_inference

logger = logging.getLogger(__name__)


class MLService:
    """Service for ML-based ECG (image) analysis + access to other models."""

    def __init__(self):
        # Legacy class names kept (these may not perfectly match newer models)
        self.class_names = [
            "Normal",
            "Atrial Fibrillation",
            "Atrial Flutter",
            "Ventricular Tachycardia",
            "Ventricular Fibrillation",
            "Bradycardia",
            "Tachycardia",
            "Premature Ventricular Contraction",
            "Abnormal"
        ]
        self.confidence_threshold = 0.7
        self._inference = get_inference()

    async def analyze_ecg(self, processed_data: Dict[str, Any]) -> Dict[str, Any]:
        """Analyze ECG image (backward compatible entrypoint)."""
        input_data = processed_data.get("processed_data")
        if input_data is None:
            return await self._fallback_analysis(processed_data)
        try:
            arr = np.array(input_data, dtype=np.float32)
            # Some preprocessing pipelines may deliver single-channel; expand to 3 if model expects 3
            if arr.ndim == 4 and arr.shape[-1] == 1:
                arr = np.repeat(arr, 3, axis=-1)
            result = self._inference.predict_ecg_image(arr)
            if "error" in result:
                logger.warning(f"Falling back due to inference error: {result['error']}")
                return await self._fallback_analysis(processed_data)
            raw_probs = result["result"]["raw_output"]
            predicted_class_idx = int(result["result"]["top_index"]) if result["result"].get("top_index") is not None else 0
            confidence = float(raw_probs[predicted_class_idx]) if raw_probs else 0.0
            predicted_class = self.class_names[predicted_class_idx] if predicted_class_idx < len(self.class_names) else f"Class_{predicted_class_idx}"
            inference_time = result.get("metadata", {}).get("inference_time")  # placeholder
            analysis_details = await self._generate_detailed_analysis(np.array(raw_probs), processed_data, inference_time or 0.0)
            recommendations = await self._generate_recommendations(predicted_class, confidence, analysis_details)
            meta = result.get("metadata", {})
            return {
                "prediction": predicted_class,
                "confidence": confidence,
                "details": analysis_details,
                "recommendations": recommendations,
                "inference_time": inference_time or analysis_details.get("inference_metrics", {}).get("processing_time", 0.0),
                "model_version": meta.get("trained_at") or meta.get("version") or "unknown",
                "timestamp": datetime.utcnow().isoformat()
            }
        except Exception as e:  # pragma: no cover - defensive
            logger.error(f"Error in analyze_ecg: {e}")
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
    
    async def _generate_recommendations(
        self,
        prediction: str,
        confidence: float,
        details: Dict[str, Any]
    ) -> List[str]:
        """Generate medical recommendations based on analysis"""
        
        recommendations = []
        
        # Confidence-based recommendations
        if confidence < self.confidence_threshold:
            recommendations.append("Low confidence prediction - consider retaking ECG or consulting a cardiologist")
        
        # Condition-specific recommendations
        if prediction == "Normal":
            if confidence > 0.9:
                recommendations.append("ECG appears normal - maintain regular heart health monitoring")
            else:
                recommendations.append("ECG likely normal - continue routine monitoring")
        
        elif "Atrial Fibrillation" in prediction:
            recommendations.extend([
                "Irregular heart rhythm detected - immediate medical consultation recommended",
                "Monitor for symptoms like palpitations, dizziness, or shortness of breath",
                "Consider anticoagulation therapy as advised by your doctor"
            ])
        
        elif "Ventricular" in prediction:
            recommendations.extend([
                "Serious arrhythmia detected - seek immediate medical attention",
                "Do not delay medical consultation",
                "Monitor vital signs closely"
            ])
        
        elif "Tachycardia" in prediction:
            recommendations.extend([
                "Fast heart rate detected - consult with healthcare provider",
                "Monitor triggers such as caffeine, stress, or medications",
                "Consider lifestyle modifications"
            ])
        
        elif "Bradycardia" in prediction:
            recommendations.extend([
                "Slow heart rate detected - medical evaluation recommended",
                "Monitor for symptoms like fatigue, dizziness, or fainting",
                "Review current medications with your doctor"
            ])
        
        else:  # Abnormal or other conditions
            recommendations.extend([
                "Abnormal ECG pattern detected - medical consultation recommended",
                "Follow up with a cardiologist for detailed evaluation",
                "Avoid strenuous activities until cleared by a doctor"
            ])
        
        # Quality-based recommendations
        image_quality = details.get("image_quality", {})
        if image_quality.get("quality_score", 100) < 70:
            recommendations.append("Consider retaking ECG with better image quality for more accurate analysis")
        
        # Uncertainty-based recommendations
        uncertainty = details.get("uncertainty_score", 0)
        if uncertainty > 0.8:
            recommendations.append("High uncertainty in prediction - professional medical review strongly recommended")
        
        # General recommendations
        recommendations.extend([
            "This AI analysis is for screening purposes only and should not replace professional medical advice",
            "Always consult with a qualified cardiologist for proper diagnosis and treatment"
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

