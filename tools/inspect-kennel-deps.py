import pathlib, struct, sys
root=pathlib.Path(sys.argv[1])
for name in ["kennel","kennel-read","kennel-term","kennel-calc","kennel-edit","kennel-music"]:
    data=(root/name).read_bytes()
    e="<" if data[5]==1 else ">"
    phoff=struct.unpack_from(e+"I",data,28)[0]
    phentsize,phnum=struct.unpack_from(e+"HH",data,42)
    loads=[]
    dyn=None
    for i in range(phnum):
        o=phoff+i*phentsize
        p_type,p_offset,p_vaddr,p_paddr,p_filesz,p_memsz,p_flags,p_align=struct.unpack_from(e+"IIIIIIII",data,o)
        if p_type==1: loads.append((p_vaddr,p_offset,p_filesz))
        if p_type==2: dyn=(p_offset,p_filesz)
    if not dyn:
        print(name+": no PT_DYNAMIC")
        continue
    tags=[]
    for off in range(dyn[0],dyn[0]+dyn[1],8):
        tag,val=struct.unpack_from(e+"II",data,off)
        if tag==0: break
        tags.append((tag,val))
    strtab_v=next((v for t,v in tags if t==5),None)
    if strtab_v is None:
        print(name+": no DT_STRTAB")
        continue
    strtab_off=None
    for v,o,sz in loads:
        if v <= strtab_v < v+sz:
            strtab_off=o+(strtab_v-v); break
    needed=[]
    for t,v in tags:
        if t==1 and strtab_off is not None:
            start=strtab_off+v
            end=data.find(b"\0",start)
            needed.append(data[start:end].decode("utf-8","replace"))
    print(name+": "+(", ".join(needed) if needed else "(none found)"))
