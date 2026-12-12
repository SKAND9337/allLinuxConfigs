function webcamREAR --wraps='scrcpy --video-source=camera --v4l2-sink=/dev/video0 --no-playback -m 1920 --capture-orientation=flip270' --wraps='scrcpy --video-source=camera --v4l2-sink=/dev/video0 --no-window -m 1920 --capture-orientation=flip270' --description 'alias webcamREAR scrcpy --video-source=camera --v4l2-sink=/dev/video0 --no-window -m 1920 --capture-orientation=flip270'
    scrcpy --video-source=camera --v4l2-sink=/dev/video0 --no-window -m 1920 --capture-orientation=flip270 $argv
end
