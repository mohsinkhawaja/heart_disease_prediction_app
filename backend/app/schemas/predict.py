"""Schemas for unified medical AI prediction endpoint."""
from typing import List, Optional, Any, Dict
from pydantic import BaseModel, Field, validator

ALLOWED_MODELS = {"ecg_image", "arrhythmia", "heart_sound"}


class PredictRequest(BaseModel):
    model: str = Field(..., description="Target model identifier: ecg_image | arrhythmia | heart_sound")
    data: List[Any] = Field(..., description="Numeric data. Image: 2D/3D list. Signal/audio: 1D list.")
    reshape: Optional[List[int]] = Field(None, description="Explicit shape to reshape flat list before processing.")

    @validator("model")
    def validate_model(cls, v: str):
        if v not in ALLOWED_MODELS:
            raise ValueError(f"Unsupported model '{v}'. Allowed: {sorted(ALLOWED_MODELS)}")
        return v


class PredictionResult(BaseModel):
    top_index: Optional[int]
    top_probability: Optional[float]
    raw_output: List[float]
    labels: Optional[List[str]] = None


class PredictResponse(BaseModel):
    model: str
    input_shape: List[int]
    processed_shape: List[int]
    result: PredictionResult
    metadata: Dict[str, Any] = {}
    processing_ms: float
    warnings: List[str] = []
    timestamp: str
    disclaimer: str = Field(
        "AI outputs are for screening support only and do not constitute medical diagnosis.",
        description="Regulatory / safety disclaimer",
    )
