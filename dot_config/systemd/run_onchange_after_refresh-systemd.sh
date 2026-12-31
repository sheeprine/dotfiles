#!/bin/sh

systemctl --user daemon-reload
systemctl --user enable nvim-state-cleanup.timer
systemctl --user start nvim-state-cleanup.timer
