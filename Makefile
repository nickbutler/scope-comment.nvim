.PHONY: test

test:
	nvim --headless --noplugin -u tests/minimal_init.lua \
		-c "lua require('mini.test').run_file('tests/scope_comment_spec.lua')"
