import numpy as np
import tensorflow as tf

class ECGInference:
    def __init__(self, model_path="app/ai_model/model.tflite"):
        self.interpreter = tf.lite.Interpreter(model_path=model_path)
        self.interpreter.allocate_tensors()
        self.input_details = self.interpreter.get_input_details()
        self.output_details = self.interpreter.get_output_details()

    def predict(self, ecg_signal: np.ndarray):
        # Preprocess (ensure correct shape)
        if len(ecg_signal.shape) == 1:
            ecg_signal = ecg_signal.reshape(1, -1, 1)
        self.interpreter.set_tensor(self.input_details[0]['index'], ecg_signal.astype(np.float32))
        self.interpreter.invoke()
        output = self.interpreter.get_tensor(self.output_details[0]['index'])
        predicted_class = int(np.argmax(output))
        return {
            "class_index": predicted_class,
            "probabilities": output.tolist()
        }
