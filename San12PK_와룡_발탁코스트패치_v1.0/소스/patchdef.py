import struct
B=0x37366000
def edits():
    e=[]
    for ab in range(4):
        e.append((0x374ADF00-B+ab*52, bytes([1]*51)))
    e.append((0x374AC558-B, struct.pack('<4i',40000,40000,40000,40000)))
    e.append((0x374AC5C0-B, struct.pack('<3i',-7000000,3,7)))
    return e
def orig():
    e=[]
    for ab in range(4): e.append((0x374ADF00-B+ab*52, bytes(51)))
    e.append((0x374AC558-B, bytes(16)))
    e.append((0x374AC5C0-B, struct.pack('<3i',7000000,1,12)))
    return e
