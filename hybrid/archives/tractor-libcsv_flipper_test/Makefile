SRCS := tractor-libcsv_flipper_test.c libcsv.c
OBJS := $(SRCS:.c=.o)

%.o : %.c
	$(CC) -c $(CPPFLAGS) $(CFLAGS) -I. $< -o $@

tractor-libcsv_flipper_test: $(OBJS)
	$(CC) $(LDFLAGS) -o tractor-libcsv_flipper_test $(OBJS)

clean:
	$(RM) tractor-libcsv_flipper_test $(OBJS)

install: tractor-libcsv_flipper_test
	mkdir -p $(PREFIX)/bin
	cp tractor-libcsv_flipper_test $(PREFIX)/bin
