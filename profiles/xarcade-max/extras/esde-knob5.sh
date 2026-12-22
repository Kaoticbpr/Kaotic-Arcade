#!/bin/bash
# Lets the Arcade2TV-XR MAX work in ES-DE menus with the rear right knob on 5 (VPX mode). Linux only.
# Use:  ./esde-knob5.sh /path/to/ES-DE.AppImage      or as a Steam launch option:  /path/to/esde-knob5.sh %command%
# Visual Pinball needs the raw joystick: its launch script must run  unset SDL_GAMECONTROLLERCONFIG  first.
# The accelerometer axes are deliberately left out, so bumping the deck can't scroll menus.
M="a:b0,b:b1,x:b2,y:b3,back:b17,start:b7,leftshoulder:b6,rightshoulder:b16,lefttrigger:b4,righttrigger:b9,leftstick:b5,rightstick:b8,dpup:h0.1,dpright:h0.2,dpdown:h0.4,dpleft:h0.8,leftx:a3,lefty:a4,platform:Linux,"
export SDL_GAMECONTROLLERCONFIG="${SDL_GAMECONTROLLERCONFIG:+$SDL_GAMECONTROLLERCONFIG
}0300b687be320000a220000011010000,X-Arcade MAX (VPX mode),$M
03000000be320000a220000011010000,X-Arcade MAX (VPX mode),$M"
exec "$@"
