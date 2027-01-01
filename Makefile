NVIM ?= nvim
TESTS := $(wildcard tests/*.lua)

.PHONY: test
test:
	@status=0; \
	for test in $(TESTS); do \
		printf '%s\n' "$$test"; \
		$(NVIM) --headless -u NONE --noplugin -i NONE -l "$$test" || status=1; \
	done; \
	exit $$status
