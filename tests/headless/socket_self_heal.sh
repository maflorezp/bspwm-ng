# The control socket outlives its filesystem name: if the path is removed,
# bspwm must bind it again, or every bspc (keybinds, bars) fails until the
# session ends.

echo ""
echo "== Socket self-heal =="

SOCK_PATH=${BSPWM_SOCKET:-$($BSPC --print-socket-path 2>/dev/null)}

if [ -S "$SOCK_PATH" ]; then
	rm -f "$SOCK_PATH"
	sleep 0.3
	assert_ok "a removed socket path is bound again" test -S "$SOCK_PATH"
	assert_ok "and bspc reaches bspwm through it" $BSPC wm -g

	# Without inotify (or if it missed the event), SIGUSR1 rebinds by hand.
	kill -USR1 "$BSPWM_PID"
	sleep 0.3
	assert_ok "SIGUSR1 rebinds the socket" $BSPC wm -g
	assert_ok "and bspwm survives it" kill -0 "$BSPWM_PID"
else
	printf "%b\n" "  ${YELLOW}SKIP${NC}: socket self-heal (socket path not found: $SOCK_PATH)"
fi
