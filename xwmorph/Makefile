# xwmorph - Versatile X Window Manager
# See LICENSE file for copyright and license details.

include config.mk

SRC = drw.c xwmorph.c util.c
OBJ = ${SRC:.c=.o}

all: xwmorph

.c.o:
	${CC} -c ${CFLAGS} $<

${OBJ}: config.h modules.h config.mk

config.h:
	cp config.def.h $@

modules.h:
	cp modules.def.h $@

xwmorph: ${OBJ}
	${CC} -o $@ ${OBJ} ${LDFLAGS}

clean:
	rm -f xwmorph ${OBJ} xwmorph-${VERSION}.tar.gz

dist: clean
	mkdir -p xwmorph-${VERSION}
	cp -R LICENSE Makefile README.md config.def.h config.mk\
		xwmorph.1 drw.h util.h ${SRC} xwmorph-${VERSION}
	tar -cf xwmorph-${VERSION}.tar xwmorph-${VERSION}
	gzip xwmorph-${VERSION}.tar
	rm -rf xwmorph-${VERSION}

install: all
	mkdir -p ${DESTDIR}${PREFIX}/bin
	cp -f xwmorph ${DESTDIR}${PREFIX}/bin/xwmorph
	chmod 755 ${DESTDIR}${PREFIX}/bin/xwmorph
	cp -f rxm ${DESTDIR}${PREFIX}/bin/rxm
	chmod 755 ${DESTDIR}${PREFIX}/bin/rxm
	mkdir -p ${DESTDIR}${MANPREFIX}/man1
	sed "s/VERSION/${VERSION}/g" < xwmorph.1 > ${DESTDIR}${MANPREFIX}/man1/xwmorph.1
	chmod 644 ${DESTDIR}${MANPREFIX}/man1/xwmorph.1

uninstall:
	rm -f ${DESTDIR}${PREFIX}/bin/xwmorph\
		${DESTDIR}${MANPREFIX}/man1/xwmorph.1
	rm -f ${DESTDIR}${PREFIX}/bin/rxm

.PHONY: all clean dist install uninstall
