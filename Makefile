# This is just a central place to run commands

all: apply

.PHONY: apply
apply:
	chezmoi apply

.PHONY: status
status:
	chezmoi status

.PHONY: diff
diff:
	chezmoi diff

.PHONY: apply-root
apply-root:
	 sudo chezmoi -S system -D / apply

.PHONY: apply-root-vm
apply-root-vm:
	 sudo chezmoi -S system -D / --override-data '{"profile":"vm"}' apply

.PHONY: sync-nvim-pack-lock
sync-nvim-pack-lock:
	cp ~/.config/nvim/nvim-pack-lock.json ./home/dot_config/nvim/

.PHONY: git-setup
git-setup:
	git config diff.age.textconv "chezmoi decrypt"
