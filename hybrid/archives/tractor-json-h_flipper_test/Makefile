%.o : %.c
	$(CC) -c $(CPPFLAGS) $(CFLAGS) -I. $< -o $@

tractor-json-h_flipper_test: tractor-json-h_flipper_test.o
	$(CC) $(LDFLAGS) -o tractor-json-h_flipper_test tractor-json-h_flipper_test.o

clean:
	$(RM) tractor-json-h_flipper_test tractor-json-h_flipper_test.o

install: tractor-json-h_flipper_test
	mkdir -p $(PREFIX)/bin
	cp tractor-json-h_flipper_test $(PREFIX)/bin
