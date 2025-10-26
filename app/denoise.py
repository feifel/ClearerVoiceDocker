import sys
import os

# Set cache directory explicitly
os.environ['HF_HOME'] = '/app/cache'
os.environ['TRANSFORMERS_CACHE'] = '/app/cache'
os.environ['HUGGINGFACE_HUB_CACHE'] = '/app/cache'
# Set the ModelScope cache directory BEFORE importing ClearVoice  
os.environ['MODELSCOPE_CACHE'] = '/app/cache'  
# Set the model cache directory to your preferred location  
os.environ['CLEARVOICE_MODEL_CACHE'] = '/app/cache'  

# Try to set offline mode  
#os.environ['TRANSFORMERS_OFFLINE'] = '1'  
#os.environ['HF_DATASETS_OFFLINE'] = '1'  
#os.environ['MODELSCOPE_OFFLINE'] = '1'  

from huggingface_hub import hf_hub_download

# Download the model to a specific location
model_path = hf_hub_download(
    repo_id="alibabasglab/MossFormer2_SE_48K",
    filename="last_best_checkpoint.pt",
    cache_dir="/app/cache"
)


# Now import ClearVoice  
from clearvoice import ClearVoice  

def main():
    if len(sys.argv) != 3:
        print("Usage: python denoise.py <input_wav> <output_wav>")
        sys.exit(1)

    input_path = sys.argv[1]
    output_path = sys.argv[2]

    # Check if model exists in cache  
    model_path = '/app/cache/models--alibabasglab--MossFormer2_SE_48K'  
    if os.path.exists(model_path):  
        print(f"Model found in cache at {model_path}")  
    else:  
        print(f"Model not found in cache at {model_path}")  

    # Initialize ClearVoice with the MossFormer2_SE_48K model
    model = ClearVoice(task='speech_enhancement', model_names=['MossFormer2_SE_48K'])

    # Process the audio file
    output_wav = model(input_path=input_path, online_write=False)

    # Write the enhanced audio to the output file
    model.write(output_wav, output_path=output_path)

    print(f"Enhanced audio saved to {output_path}")

if __name__ == "__main__":
    main()
