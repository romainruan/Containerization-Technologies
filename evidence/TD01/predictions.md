1. stop: same ID, state exited, curl fails, image still present
2. start: same ID as original, state running, curl succeed, image present
3. stop+rm: container gone from docker ps -a, curl fails, image still present
4. recreate: NEW ID, state running, curl succeed, image present
