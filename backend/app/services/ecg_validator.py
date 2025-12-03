"""
ECG Image Validator Service
Validates if an uploaded image is likely an ECG image to prevent misuse
"""
import logging
from typing import Dict, Any, Union, Tuple
from PIL import Image
import numpy as np
import cv2
import io

logger = logging.getLogger(__name__)


class ECGImageValidator:
    """Validator to check if an image is likely an ECG"""
    
    def __init__(self):
        # Validation thresholds
        self.min_width = 200
        self.min_height = 150
        self.max_aspect_ratio = 5.0  # ECG images are typically wide
        self.min_aspect_ratio = 0.5
        self.grayscale_threshold = 0.85  # 85% grayscale similarity
        self.min_edge_density = 0.02  # Minimum edge density for waveforms
        self.grid_line_threshold = 3  # Minimum horizontal lines
        
    def validate_image(self, image: Union[str, bytes, Image.Image]) -> Dict[str, Any]:
        """
        Validate if an image is likely an ECG
        
        Args:
            image: Image path, bytes, or PIL Image
            
        Returns:
            Dictionary with validation results:
            {
                'is_valid': bool,
                'confidence': float,
                'reason': str,
                'checks': dict
            }
        """
        try:
            # Convert to PIL Image if needed
            if isinstance(image, (bytes, bytearray)):
                pil_image = Image.open(io.BytesIO(image))
            elif isinstance(image, str):
                pil_image = Image.open(image)
            elif isinstance(image, Image.Image):
                pil_image = image
            else:
                return self._invalid_result("Unsupported image type")
            
            # Convert to numpy array for analysis
            img_array = np.array(pil_image)
            
            # Run validation checks
            checks = {}
            
            # 1. Check image dimensions
            dimension_check = self._check_dimensions(img_array)
            checks['dimensions'] = dimension_check
            if not dimension_check['passed']:
                return self._invalid_result(dimension_check['reason'], checks)
            
            # 2. Check if image is grayscale/monochrome (ECG images are typically grayscale)
            grayscale_check = self._check_grayscale(img_array)
            checks['grayscale'] = grayscale_check
            
            # 3. Check for ECG-like patterns (edges, waveforms)
            pattern_check = self._check_ecg_patterns(img_array)
            checks['patterns'] = pattern_check
            
            # 4. Check for horizontal grid lines (ECG paper characteristic)
            grid_check = self._check_grid_lines(img_array)
            checks['grid_lines'] = grid_check
            
            # Calculate overall confidence
            confidence = self._calculate_confidence(checks)
            
            # Determine if valid based on confidence
            is_valid = confidence >= 0.5
            
            if is_valid:
                return {
                    'is_valid': True,
                    'confidence': confidence,
                    'reason': 'Image appears to be an ECG',
                    'checks': checks
                }
            else:
                reason = self._get_failure_reason(checks)
                return {
                    'is_valid': False,
                    'confidence': confidence,
                    'reason': reason,
                    'checks': checks
                }
                
        except Exception as e:
            logger.error(f"Error validating image: {str(e)}", exc_info=True)
            return self._invalid_result(f"Validation error: {str(e)}")
    
    def _check_dimensions(self, img_array: np.ndarray) -> Dict[str, Any]:
        """Check if image dimensions are reasonable for ECG"""
        height, width = img_array.shape[:2]
        
        if width < self.min_width or height < self.min_height:
            return {
                'passed': False,
                'reason': f'Image too small ({width}x{height}). ECG images should be at least {self.min_width}x{self.min_height}',
                'width': width,
                'height': height
            }
        
        aspect_ratio = width / height
        if aspect_ratio > self.max_aspect_ratio or aspect_ratio < self.min_aspect_ratio:
            return {
                'passed': False,
                'reason': f'Unusual aspect ratio ({aspect_ratio:.2f}). ECG images typically have aspect ratio between {self.min_aspect_ratio} and {self.max_aspect_ratio}',
                'aspect_ratio': aspect_ratio
            }
        
        return {
            'passed': True,
            'width': width,
            'height': height,
            'aspect_ratio': aspect_ratio
        }
    
    def _check_grayscale(self, img_array: np.ndarray) -> Dict[str, Any]:
        """Check if image is predominantly grayscale (ECG characteristic)"""
        # Convert to RGB if needed
        if len(img_array.shape) == 2:
            # Already grayscale
            return {
                'passed': True,
                'is_grayscale': True,
                'grayscale_score': 1.0
            }
        
        if img_array.shape[2] == 4:  # RGBA
            img_array = img_array[:, :, :3]
        
        # Calculate color variance
        r, g, b = img_array[:, :, 0], img_array[:, :, 1], img_array[:, :, 2]
        
        # Check if R, G, B channels are similar (grayscale characteristic)
        rg_diff = np.abs(r.astype(float) - g.astype(float)).mean()
        rb_diff = np.abs(r.astype(float) - b.astype(float)).mean()
        gb_diff = np.abs(g.astype(float) - b.astype(float)).mean()
        
        avg_diff = (rg_diff + rb_diff + gb_diff) / 3
        grayscale_score = max(0, 1 - (avg_diff / 255))
        
        is_grayscale = grayscale_score >= self.grayscale_threshold
        
        return {
            'passed': is_grayscale,
            'is_grayscale': is_grayscale,
            'grayscale_score': float(grayscale_score),
            'avg_channel_diff': float(avg_diff)
        }
    
    def _check_ecg_patterns(self, img_array: np.ndarray) -> Dict[str, Any]:
        """Check for ECG-like waveform patterns using edge detection"""
        # Convert to grayscale for edge detection
        if len(img_array.shape) == 3:
            gray = cv2.cvtColor(img_array, cv2.COLOR_RGB2GRAY)
        else:
            gray = img_array
        
        # Apply Canny edge detection
        edges = cv2.Canny(gray, 50, 150)
        
        # Calculate edge density
        edge_density = np.sum(edges > 0) / edges.size
        
        # ECG images should have moderate edge density (waveforms)
        has_patterns = edge_density >= self.min_edge_density
        
        return {
            'passed': has_patterns,
            'edge_density': float(edge_density),
            'has_waveform_patterns': has_patterns
        }
    
    def _check_grid_lines(self, img_array: np.ndarray) -> Dict[str, Any]:
        """Check for horizontal grid lines (ECG paper characteristic)"""
        # Convert to grayscale
        if len(img_array.shape) == 3:
            gray = cv2.cvtColor(img_array, cv2.COLOR_RGB2GRAY)
        else:
            gray = img_array
        
        # Detect horizontal lines using morphological operations
        horizontal_kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (40, 1))
        detect_horizontal = cv2.morphologyEx(gray, cv2.MORPH_OPEN, horizontal_kernel, iterations=2)
        
        # Count horizontal line pixels
        horizontal_lines = np.sum(detect_horizontal > 100)
        
        # Normalize by image size
        line_density = horizontal_lines / gray.size
        
        # ECG images typically have grid lines
        has_grid = line_density > 0.001  # Lowered threshold for flexibility
        
        return {
            'passed': has_grid,
            'line_density': float(line_density),
            'has_grid_lines': has_grid
        }
    
    def _calculate_confidence(self, checks: Dict[str, Any]) -> float:
        """Calculate overall confidence that image is an ECG"""
        confidence = 0.0
        
        # Dimensions check (required)
        if checks['dimensions']['passed']:
            confidence += 0.2
        
        # Grayscale check (important for ECG)
        if checks['grayscale']['passed']:
            confidence += 0.3
        else:
            # Partial credit based on grayscale score
            confidence += 0.3 * checks['grayscale']['grayscale_score']
        
        # Pattern check (waveforms)
        if checks['patterns']['passed']:
            confidence += 0.3
        else:
            # Partial credit based on edge density
            edge_density = checks['patterns']['edge_density']
            confidence += 0.3 * min(1.0, edge_density / self.min_edge_density)
        
        # Grid lines check (nice to have but not required)
        if checks['grid_lines']['passed']:
            confidence += 0.2
        
        return min(1.0, confidence)
    
    def _get_failure_reason(self, checks: Dict[str, Any]) -> str:
        """Get human-readable reason for validation failure"""
        reasons = []
        
        if not checks['grayscale']['passed']:
            reasons.append("Image appears to be a color photo rather than a grayscale ECG")
        
        if not checks['patterns']['passed']:
            reasons.append("No ECG waveform patterns detected")
        
        if not checks['grid_lines']['passed']:
            reasons.append("No ECG grid lines detected")
        
        if reasons:
            return "This doesn't appear to be an ECG image. " + ". ".join(reasons) + ". Please upload a valid ECG image."
        
        return "This doesn't appear to be an ECG image. Please upload a valid ECG image."
    
    def _invalid_result(self, reason: str, checks: Dict = None) -> Dict[str, Any]:
        """Return invalid result"""
        return {
            'is_valid': False,
            'confidence': 0.0,
            'reason': reason,
            'checks': checks or {}
        }


# Singleton instance
_validator_instance = None


def get_ecg_validator() -> ECGImageValidator:
    """Get singleton ECG validator instance"""
    global _validator_instance
    
    if _validator_instance is None:
        _validator_instance = ECGImageValidator()
    
    return _validator_instance
