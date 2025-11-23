import torch
import os

# Load the model
model_path = "ai_models/ecg_image_model/resnet18_ecg_finetuned_simple.pth"
model = torch.load(model_path, map_location='cpu')

print("Model type:", type(model))
if isinstance(model, dict):
    print("Model keys:", model.keys())
    if 'fc.weight' in model:
        print(f"Number of classes: {model['fc.weight'].shape[0]}")
    elif 'state_dict' in model:
        print(f"Number of classes: {model['state_dict']['fc.weight'].shape[0]}")
else:
    print(f"Number of classes: {model.fc.out_features}")

# Check training data classes
train_dir = "ai_models/ecg_image_model/ECG_Image_data/train"
if os.path.exists(train_dir):
    classes = sorted(os.listdir(train_dir))
    print(f"\nTraining classes ({len(classes)}):")
    for i, cls in enumerate(classes):
        print(f"  {i}: {cls}")
