from fastapi import APIRouter, UploadFile, File, Depends, HTTPException
import shutil, os
from backend.ai_models.ecg_image_model.ecg_inference import ECGImagePredictor
from backend.app.core.database import get_db  # your db dependency
from backend.app.models.ecg_record import ECGRecord  # your ORM model (example)

router = APIRouter()
MODEL_PATH = "backend/ai_models/ecg_image_model/best_model.pth"
predictor = ECGImagePredictor(MODEL_PATH, device="cpu")  # use CPU for shared hosting or "cuda" locally

@router.post("/predict_ecg_image")
async def predict_ecg_image(file: UploadFile = File(...), db=Depends(get_db)):
    # basic validation
    if not file.content_type.startswith("image/"):
        raise HTTPException(status_code=400, detail="File must be an image")

    # save temporary
    tmp_path = f"/tmp/{file.filename}"
    with open(tmp_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    try:
        result = predictor.predict_from_path(tmp_path)
        # OPTIONAL: store record in DB
        # rec = ECGRecord(user_id=..., filename=file.filename, prediction=result["prediction"], confidence=result["confidence"])
        # db.add(rec); db.commit()

        return {"success": True, "result": result}
    finally:
        try:
            os.remove(tmp_path)
        except Exception:
            pass
