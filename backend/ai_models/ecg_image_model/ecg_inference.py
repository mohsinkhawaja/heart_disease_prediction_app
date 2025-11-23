import os
from typing import Tuple, Dict, List, Union
from PIL import Image
import io

import torch
from torchvision import transforms

try:
    import onnxruntime as ort
except Exception:
    ort = None

class ECGImagePredictor:
    def __init__(self,
                 model_path: str,
                 device: Union[str, torch.device] = None,
                 labels: List[str] = None,
                 input_size: Tuple[int,int] = (224,224)):
        self.model_path = model_path
        self.input_size = input_size
        self.labels = labels or [
            "Myocardial Infarction",
            "History of MI",
            "Abnormal Heartbeat",
            "Normal"
        ]

        # device selection
        if device is None:
            self.device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
        else:
            self.device = torch.device(device)

        # set up transforms (match what you used in training)
        self.transform = transforms.Compose([
            transforms.Resize(self.input_size),
            transforms.ToTensor(),
            # Add normalization if used in training, e.g.:
            # transforms.Normalize(mean=[0.485,0.456,0.406], std=[0.229,0.224,0.225])
        ])

        # load model depending on format
        self.model_format = None
        self.model = None
        self.ort_session = None
        self._load_model()

    def _load_model(self):
        ext = os.path.splitext(self.model_path)[1].lower()
        if ext in [".pth", ".pt", ".bin"]:
            # Try TorchScript first if .pt; otherwise load state_dict .pth
            try:
                # attempt torch.jit load
                if ext == ".pt":
                    self.model = torch.jit.load(self.model_path, map_location=self.device)
                    self.model.eval()
                    self.model_format = "torchscript"
                else:
                    # assume a regular state_dict or full model
                    loaded = torch.load(self.model_path, map_location=self.device)
                    if isinstance(loaded, dict) and "state_dict" in loaded:
                        # user saved checkpoint
                        state = loaded["state_dict"]
                        # you should reconstruct model architecture and load state_dict here
                        raise RuntimeError("State-dict style .pth loaded — you must supply model class to load weights.")
                    else:
                        # saved full model
                        self.model = loaded
                        self.model.to(self.device)
                        self.model.eval()
                        self.model_format = "pytorch"
            except Exception as e:
                raise RuntimeError(f"Failed to load PyTorch model: {e}")
        elif ext == ".onnx":
            if ort is None:
                raise RuntimeError("onnxruntime not installed. Install via `pip install onnxruntime`")
            self.ort_session = ort.InferenceSession(self.model_path)
            self.model_format = "onnx"
        else:
            raise ValueError(f"Unsupported model extension: {ext}")

    def _prepare_tensor(self, image: Union[str, bytes, Image.Image]):
        if isinstance(image, (bytes, bytearray)):
            image = Image.open(io.BytesIO(image)).convert("RGB")
        elif isinstance(image, str):
            image = Image.open(image).convert("RGB")
        elif isinstance(image, Image.Image):
            image = image.convert("RGB")
        else:
            raise ValueError("Unsupported image type")

        x = self.transform(image).unsqueeze(0)  # 1,C,H,W
        return x

    def predict_from_bytes(self, image_bytes: bytes) -> Dict:
        tensor = self._prepare_tensor(image_bytes)
        return self._predict_tensor(tensor)

    def predict_from_path(self, image_path: str) -> Dict:
        tensor = self._prepare_tensor(image_path)
        return self._predict_tensor(tensor)

    def _predict_tensor(self, tensor: torch.Tensor) -> Dict:
        if self.model_format in ("pytorch", "torchscript"):
            tensor = tensor.to(self.device)
            with torch.no_grad():
                outputs = self.model(tensor)
                if isinstance(outputs, (list, tuple)):
                    outputs = outputs[0]
                probs = torch.softmax(outputs, dim=1).cpu().numpy()[0]
                pred_idx = int(probs.argmax())
                return {
                    "prediction": self.labels[pred_idx],
                    "pred_index": pred_idx,
                    "confidence": float(probs[pred_idx]),
                    "raw_probs": probs.tolist()
                }
        elif self.model_format == "onnx":
            # prepare numpy
            import numpy as np
            np_input = tensor.numpy()
            input_name = self.ort_session.get_inputs()[0].name
            outputs = self.ort_session.run(None, {input_name: np_input})
            logits = outputs[0]
            # apply softmax manually
            exp = np.exp(logits - np.max(logits, axis=1, keepdims=True))
            probs = exp / exp.sum(axis=1, keepdims=True)
            probs = probs[0]
            pred_idx = int(probs.argmax())
            return {
                "prediction": self.labels[pred_idx],
                "pred_index": pred_idx,
                "confidence": float(probs[pred_idx]),
                "raw_probs": probs.tolist()
            }
        else:
            raise RuntimeError("Unsupported model format for inference")
