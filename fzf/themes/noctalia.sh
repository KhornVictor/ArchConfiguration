fzf_theme_opts="\
--color=bg+:#4f444a
--color=bg:#181216
--color=spinner:#ecdfe5
--color=hl:#ffb4ab
--color=fg:#ecdfe5
--color=header:#ffb4ab
--color=info:#f5b2e1
--color=pointer:#ecdfe5
--color=marker:#d2c2ca
--color=fg+:#ecdfe5
--color=prompt:#f5b2e1
--color=hl+:#ffb4ab
--color=selected-bg:#4f444a
--color=border:#4f444a
--color=label:#ecdfe5"

export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:+$FZF_DEFAULT_OPTS
}$fzf_theme_opts"
