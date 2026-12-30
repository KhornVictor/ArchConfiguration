fzf_theme_opts="\
--color=bg+:#53433e
--color=bg:#1a110e
--color=spinner:#f1dfd9
--color=hl:#ffb4ab
--color=fg:#f1dfd9
--color=header:#ffb4ab
--color=info:#ffb599
--color=pointer:#f1dfd9
--color=marker:#d8c2ba
--color=fg+:#f1dfd9
--color=prompt:#ffb599
--color=hl+:#ffb4ab
--color=selected-bg:#53433e
--color=border:#53433e
--color=label:#f1dfd9"

export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:+$FZF_DEFAULT_OPTS
}$fzf_theme_opts"
