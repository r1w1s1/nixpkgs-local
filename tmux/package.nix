{ tmux }:

tmux.overrideAttrs (oldAttrs: {
  patches = (oldAttrs.patches or [ ]) ++ [ ./fix-vi-mouse-autoscroll.patch ];
})
