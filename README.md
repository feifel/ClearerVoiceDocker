# ClearerVoice Docker
ClearerVoice is a tool designed for audio denoising and enhancement. I used it to remove background music from speech. 

## Build
To build the Docker image for ClearerVoice, run the following command:
```
docker build -t clearvoice-denoise-cu129 .
```

## Usage
To run the Docker container for ClearerVoice, use the following command:
```
bash cleanUpVoice.sh -in data/007-in.wav -out data/007-out.wav
```
Note, the first time it will download the model.

The autio data must have 48kHz wave format. It can be recorded with this command:
```
ffmpeg -f pulse -i alsa_output.pci-0000_11_00.6.analog-stereo.monitor -ac 1 -ar 48000 -c:a pcm_s16le data/008-in.wav

```

## Credits
https://github.com/modelscope/ClearerVoice-Studio/tree/main/clearvoice
