import torch
import os

model_path = os.path.join(
    os.path.dirname(__file__),
    "..",
    "ai_models",
    "ecg_image_model",
    "resnet18_ecg_finetuned_simple.pth"
)

print(f"Loading checkpoint from: {model_path}")
checkpoint = torch.load(model_path, map_location='cpu')

print("\nCheckpoint keys:")
for key in checkpoint.keys():
    print(f"  {key}: {checkpoint[key].shape}")

print(f"\nfc.weight shape: {checkpoint['fc.weight'].shape}")
print(f"fc.bias shape: {checkpoint['fc.bias'].shape}")
print(f"\nNumber of output classes in checkpoint: {checkpoint['fc.weight'].shape[0]}")
