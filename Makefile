TARGET      := x86_64-pc-freebsd12-elf
OO          := $(OO_PS4_TOOLCHAIN)

CXX         := clang++
LD          := ld.lld
TOOLS       := $(OO)/bin/linux
TITLE       := NEBULA HUB
TITLE_ID    := NEBU00001
CONTENT_ID  := IV0000-$(TITLE_ID)_00-NEBULAHUB0000001
VERSION     := 01.00

CXXFLAGS := \
    -Iinclude \
    --target=$(TARGET) \
    -fPIC \
    -fno-exceptions \
    -fno-asynchronous-unwind-tables \
    -fno-unwind-tables \
    -fno-rtti \
    -std=c++17 \
    -O2 \
    -D__ORBIS__ \
    -D_DEFAULT_SOURCE \
    -D_BSD_SOURCE \
    -D_POSIX_C_SOURCE=200809L \
    -isysroot $(OO) \
    -isystem $(OO)/include/c++/v1 \
    -isystem $(OO)/include \
    -Isrc \
    -rtlib=compiler-rt \
    --unwindlib=libunwind

LDFLAGS := -m elf_x86_64 -pie --script $(OO)/link.x --eh-frame-hdr -L$(OO)/lib

LIBS := \
    -lc \
    -lkernel \
    -lc++ \
    -lSDL2 \
    -lSDL2_image \
    -lSceNet \
    -lSceNetCtl \
    -lSceAudioOut \
    -lSceHttp \
    -lSceSsl \
    -lScePad \
    -lSceUserService \
    -lSceSystemService \
    -lSceVideoOut \
    -lpthread

SRCS := \
    src/main.cpp \
    src/db/database.cpp \
    src/net/fetcher.cpp \
    src/input/controller.cpp \
    src/install/installer.cpp \
    src/ui/renderer.cpp \
    src/ui/screens.cpp

OBJS := $(SRCS:.cpp=.o)

.PHONY: all clean

all: nebulahub.pkg

nebulahub.pkg: project.gp4
	$(TOOLS)/PkgTool.Core pkg_build $< .
	mv $(CONTENT_ID).pkg $@

project.gp4: eboot.bin sce_sys/about/right.sprx sce_sys/param.sfo sce_sys/icon0.png
	$(TOOLS)/create-gp4 -out $@ --content-id=$(CONTENT_ID) --files "$^"

sce_sys/param.sfo: Makefile
	rm -f $@
	$(TOOLS)/PkgTool.Core sfo_new $@
	$(TOOLS)/PkgTool.Core sfo_setentry $@ APP_TYPE --type Integer --maxsize 4 --value 1
	$(TOOLS)/PkgTool.Core sfo_setentry $@ APP_VER --type Utf8 --maxsize 8 --value '$(VERSION)'
	$(TOOLS)/PkgTool.Core sfo_setentry $@ ATTRIBUTE --type Integer --maxsize 4 --value 0
	$(TOOLS)/PkgTool.Core sfo_setentry $@ CATEGORY --type Utf8 --maxsize 4 --value gd
	$(TOOLS)/PkgTool.Core sfo_setentry $@ CONTENT_ID --type Utf8 --maxsize 48 --value '$(CONTENT_ID)'
	$(TOOLS)/PkgTool.Core sfo_setentry $@ DOWNLOAD_DATA_SIZE --type Integer --maxsize 4 --value 0
	$(TOOLS)/PkgTool.Core sfo_setentry $@ SYSTEM_VER --type Integer --maxsize 4 --value 0
	$(TOOLS)/PkgTool.Core sfo_setentry $@ TITLE --type Utf8 --maxsize 128 --value '$(TITLE)'
	$(TOOLS)/PkgTool.Core sfo_setentry $@ TITLE_ID --type Utf8 --maxsize 12 --value '$(TITLE_ID)'
	$(TOOLS)/PkgTool.Core sfo_setentry $@ VERSION --type Utf8 --maxsize 8 --value '$(VERSION)'

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

eboot.elf: $(OBJS)
	$(LD) $(OBJS) -o $@ $(LDFLAGS) $(LIBS) $(OO)/lib/crt1.o

eboot.bin: eboot.elf
	$(TOOLS)/create-fself -in=$< -out=eboot.oelf --eboot "$@" --paid 0x3800000000000011

clean:
	rm -f $(OBJS) eboot.elf eboot.oelf eboot.bin project.gp4 sce_sys/param.sfo nebulahub.pkg
