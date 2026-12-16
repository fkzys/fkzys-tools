.PHONY: install uninstall clean test man

PREFIX   = /usr
DESTDIR  =
pkgname  = fkzys-tools

BINDIR       = $(PREFIX)/bin
MANDIR       = $(PREFIX)/share/man
ZSH_COMPDIR  = $(PREFIX)/share/zsh/site-functions
BASH_COMPDIR = $(PREFIX)/share/bash-completion/completions
FISH_COMPDIR = $(PREFIX)/share/fish/vendor_completions.d
LICENSEDIR   = $(PREFIX)/share/licenses/$(pkgname)

MANPAGES = man/bash-coverage.8

man: $(MANPAGES)

man/%.8: man/%.8.md
	pandoc -s -t man -o $@ $<

clean:
	rm -f $(MANPAGES)

install:
	install -Dm755 bin/bash-coverage $(DESTDIR)$(BINDIR)/bash-coverage
	install -Dm644 completions/_bash-coverage $(DESTDIR)$(ZSH_COMPDIR)/_bash-coverage
	install -Dm644 completions/bash-coverage.bash $(DESTDIR)$(BASH_COMPDIR)/bash-coverage.bash
	install -Dm644 completions/bash-coverage.fish $(DESTDIR)$(FISH_COMPDIR)/bash-coverage.fish
	install -Dm644 man/bash-coverage.8 $(DESTDIR)$(MANDIR)/man8/bash-coverage.8
	install -Dm644 LICENSE $(DESTDIR)$(LICENSEDIR)/LICENSE

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/bash-coverage
	rm -f $(DESTDIR)$(ZSH_COMPDIR)/_bash-coverage
	rm -f $(DESTDIR)$(BASH_COMPDIR)/bash-coverage.bash
	rm -f $(DESTDIR)$(FISH_COMPDIR)/bash-coverage.fish
	rm -f $(DESTDIR)$(MANDIR)/man8/bash-coverage.8
	rm -rf $(DESTDIR)$(LICENSEDIR)/

test:
	bash tests/test_bash_coverage.sh
