"""
ECG processing service for handling ECG file processing and data extraction
"""
import os
import cv2
import numpy as np
from typing import Dict, Any, List
from PIL import Image
import asyncio
from pathlib import Path

class ECGService:
    """Service for ECG file processing and data extraction"""
    
    def __init__(self):
        self.supported_formats = ['.jpg', '.jpeg', '.png', '.pdf']
        self.target_size = (224, 224)  # Standard input size for ML models
    
    async def process_ecg_file(self, file_path: str) -> Dict[str, Any]:
        """Process ECG file and extract data for ML analysis"""
        
        if not os.path.exists(file_path):
            raise FileNotFoundError(f"ECG file not found: {file_path}")
        
        file_extension = Path(file_path).suffix.lower()
        
        if file_extension == '.pdf':
            return await self._process_pdf_ecg(file_path)
        elif file_extension in ['.jpg', '.jpeg', '.png']:
            return await self._process_image_ecg(file_path)
        else:
            raise ValueError(f"Unsupported file format: {file_extension}")
    
    async def _process_image_ecg(self, file_path: str) -> Dict[str, Any]:
        """Process ECG image file"""
        
        try:
            # Load image
            image = cv2.imread(file_path)
            if image is None:
                raise ValueError("Could not load image")
            
            # Convert to RGB
            image_rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
            
            # Get image properties
            height, width, channels = image_rgb.shape
            
            # Preprocess image for ML model
            processed_image = await self._preprocess_image(image_rgb)
            
            # Extract basic features
            features = await self._extract_image_features(image_rgb)
            
            return {
                "type": "image",
                "original_size": (width, height),
                "channels": channels,
                "processed_data": processed_image,
                "features": features,
                "file_path": file_path
            }
            
        except Exception as e:
            raise Exception(f"Error processing ECG image: {str(e)}")
    
    async def _process_pdf_ecg(self, file_path: str) -> Dict[str, Any]:
        """Process ECG PDF file"""
        
        try:
            # For PDF processing, we'll convert to image first
            # In a real implementation, you might use libraries like pdf2image
            # For now, we'll return a placeholder structure
            
            return {
                "type": "pdf",
                "pages": 1,
                "processed_data": None,
                "features": {},
                "file_path": file_path,
                "note": "PDF processing not fully implemented"
            }
            
        except Exception as e:
            raise Exception(f"Error processing ECG PDF: {str(e)}")
    
    async def _preprocess_image(self, image: np.ndarray) -> np.ndarray:
        """Preprocess ECG image for ML model"""
        
        try:
            # Resize image
            resized = cv2.resize(image, self.target_size)
            
            # Convert to grayscale for ECG analysis
            gray = cv2.cvtColor(resized, cv2.COLOR_RGB2GRAY)
            
            # Normalize pixel values
            normalized = gray.astype(np.float32) / 255.0
            
            # Apply noise reduction
            denoised = cv2.medianBlur(normalized, 3)
            
            # Enhance contrast
            enhanced = cv2.equalizeHist((denoised * 255).astype(np.uint8))
            
            # Normalize again
            final = enhanced.astype(np.float32) / 255.0
            
            # Reshape for model input (add batch and channel dimensions)
            processed = final.reshape(1, self.target_size[0], self.target_size[1], 1)
            
            return processed
            
        except Exception as e:
            raise Exception(f"Error preprocessing ECG image: {str(e)}")
    
    async def _extract_image_features(self, image: np.ndarray) -> Dict[str, Any]:
        """Extract basic features from ECG image"""
        
        try:
            # Convert to grayscale
            gray = cv2.cvtColor(image, cv2.COLOR_RGB2GRAY)
            
            # Calculate basic statistics
            mean_intensity = np.mean(gray)
            std_intensity = np.std(gray)
            min_intensity = np.min(gray)
            max_intensity = np.max(gray)
            
            # Calculate histogram
            hist = cv2.calcHist([gray], [0], None, [256], [0, 256])
            
            # Find edges (ECG signal lines)
            edges = cv2.Canny(gray, 50, 150)
            edge_count = np.sum(edges > 0)
            
            # Calculate contours (potential ECG waves)
            contours, _ = cv2.findContours(edges, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
            contour_count = len(contours)
            
            return {
                "intensity_stats": {
                    "mean": float(mean_intensity),
                    "std": float(std_intensity),
                    "min": float(min_intensity),
                    "max": float(max_intensity)
                },
                "edge_features": {
                    "edge_count": int(edge_count),
                    "contour_count": int(contour_count)
                },
                "histogram": hist.flatten().tolist()[:50]  # First 50 bins for size
            }
            
        except Exception as e:
            raise Exception(f"Error extracting ECG features: {str(e)}")
    
    async def validate_ecg_quality(self, processed_data: Dict[str, Any]) -> Dict[str, Any]:
        """Validate ECG image quality"""
        
        try:
            features = processed_data.get("features", {})
            intensity_stats = features.get("intensity_stats", {})
            
            quality_score = 0.0
            issues = []
            
            # Check contrast
            if intensity_stats.get("std", 0) < 20:
                issues.append("Low contrast - image may be too dark or too bright")
            else:
                quality_score += 25
            
            # Check if image is not completely dark or bright
            mean_intensity = intensity_stats.get("mean", 0)
            if mean_intensity < 10:
                issues.append("Image too dark")
            elif mean_intensity > 245:
                issues.append("Image too bright")
            else:
                quality_score += 25
            
            # Check for sufficient edge content (ECG signals)
            edge_count = features.get("edge_features", {}).get("edge_count", 0)
            if edge_count < 100:
                issues.append("Insufficient ECG signal detected")
            else:
                quality_score += 25
            
            # Check image size
            original_size = processed_data.get("original_size", (0, 0))
            if original_size[0] < 200 or original_size[1] < 200:
                issues.append("Image resolution too low")
            else:
                quality_score += 25
            
            return {
                "quality_score": quality_score,
                "is_acceptable": quality_score >= 50,
                "issues": issues,
                "recommendations": self._get_quality_recommendations(issues)
            }
            
        except Exception as e:
            return {
                "quality_score": 0.0,
                "is_acceptable": False,
                "issues": [f"Quality validation error: {str(e)}"],
                "recommendations": ["Please try uploading the image again"]
            }
    
    def _get_quality_recommendations(self, issues: List[str]) -> List[str]:
        """Get recommendations based on quality issues"""
        
        recommendations = []
        
        for issue in issues:
            if "contrast" in issue.lower():
                recommendations.append("Adjust image brightness and contrast")
            elif "dark" in issue.lower():
                recommendations.append("Increase image brightness")
            elif "bright" in issue.lower():
                recommendations.append("Decrease image brightness")
            elif "signal" in issue.lower():
                recommendations.append("Ensure ECG traces are clearly visible")
            elif "resolution" in issue.lower():
                recommendations.append("Use higher resolution image (minimum 200x200 pixels)")
        
        if not recommendations:
            recommendations.append("Image quality is acceptable")
        
        return recommendations
    
    async def extract_ecg_segments(self, processed_data: Dict[str, Any]) -> List[Dict[str, Any]]:
        """Extract individual ECG segments for detailed analysis"""
        
        try:
            # This is a simplified implementation
            # In a real system, you would implement sophisticated ECG segmentation
            
            if processed_data["type"] != "image":
                return []
            
            # Load original image
            image_path = processed_data["file_path"]
            image = cv2.imread(image_path, cv2.IMREAD_GRAYSCALE)
            
            if image is None:
                return []
            
            # Simple horizontal segmentation (assuming standard ECG layout)
            height, width = image.shape
            segment_height = height // 4  # Divide into 4 segments
            
            segments = []
            for i in range(4):
                y_start = i * segment_height
                y_end = min((i + 1) * segment_height, height)
                
                segment = image[y_start:y_end, :]
                
                segments.append({
                    "segment_id": i,
                    "position": {"y_start": y_start, "y_end": y_end, "x_start": 0, "x_end": width},
                    "data": segment,
                    "features": await self._analyze_segment(segment)
                })
            
            return segments
            
        except Exception as e:
            raise Exception(f"Error extracting ECG segments: {str(e)}")
    
    async def _analyze_segment(self, segment: np.ndarray) -> Dict[str, Any]:
        """Analyze individual ECG segment"""
        
        try:
            # Basic segment analysis
            mean_val = np.mean(segment)
            std_val = np.std(segment)
            
            # Find peaks (simplified)
            edges = cv2.Canny(segment, 50, 150)
            contours, _ = cv2.findContours(edges, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
            
            return {
                "mean_intensity": float(mean_val),
                "std_intensity": float(std_val),
                "contour_count": len(contours),
                "signal_present": len(contours) > 0
            }
            
        except Exception as e:
            return {
                "mean_intensity": 0.0,
                "std_intensity": 0.0,
                "contour_count": 0,
                "signal_present": False,
                "error": str(e)
            }
