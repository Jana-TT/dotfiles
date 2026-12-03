# Word-wise navigation/deletion (Ghostty sends these xterm sequences; tmux passes them through)
bindkey '^[[1;5D' backward-word   # ctrl+left
bindkey '^[[1;5C' forward-word    # ctrl+right
bindkey '^[[3;5~' kill-word       # ctrl+delete
bindkey '^W'      backward-kill-word  # ctrl+backspace (Ghostty remaps it to ^W)
