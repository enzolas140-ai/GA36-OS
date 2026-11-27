import pathlib, struct, sys
root=pathlib.Path(sys.argv[1])
for name in ["kennel","kennel-read","kennel-term","kennel-calc","kennel-edit","kennel-music","kennel-run"]:
    f=root/name
    b=f.read_bytes()[:64]
    if b[:4] != b"\x7fELF":
        print(f"{name}: NOT_ELF")
        continue
    cls={1:"ELF32",2:"ELF64"}.get(b[4],"unknown")
    endian="<" if b[5]==1 else ">"
    machine=struct.unpack(endian+"H",b[18:20])[0]
    flags=struct.unpack(endian+"I",b[36:40])[0] if cls=="ELF32" else struct.unpack(endian+"I",b[48:52])[0]
    arch={40:"ARM",183:"AArch64",62:"x86_64",3:"x86"}.get(machine,str(machine))
    print(f"{name}: {cls} {arch} e_flags=0x{flags:x}")
