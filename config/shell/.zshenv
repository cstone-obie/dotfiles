# Read by every zsh, including the non-interactive `zsh -c` that tools like
# opencode run commands in; .zshrc is not. Keep this to function and variable
# definitions: an alias like `ls -alh` here would change every script's output.
shell_config_dir="${${(%):-%x}:A:h}"
source "${shell_config_dir}/.functions.zsh"
source "${shell_config_dir}/.git-town.zsh"
for work_file in ~/.oh-my-zsh/custom/work_env/*.zsh(N); do
  source "$work_file"
done
unset shell_config_dir work_file
