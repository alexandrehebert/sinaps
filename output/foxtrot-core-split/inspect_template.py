import io
import shutil
import sys
import urllib.request
import zipfile

URL = "https://github.com/godotengine/godot/releases/download/4.6.3-stable/Godot_v4.6.3-stable_export_templates.tpz"
LENGTH = 1255918323
BLOCK = 4 * 1024 * 1024


class RemoteFile(io.RawIOBase):
    def __init__(self):
        self.pos = 0
        self.start = -1
        self.data = b""

    def seekable(self):
        return True

    def tell(self):
        return self.pos

    def seek(self, offset, whence=0):
        self.pos = (0 if whence == 0 else self.pos if whence == 1 else LENGTH) + offset
        return self.pos

    def read(self, length=-1):
        if length < 0:
            length = LENGTH - self.pos
        result = bytearray()
        while length and self.pos < LENGTH:
            if not self.start <= self.pos < self.start + len(self.data):
                self.start = self.pos // BLOCK * BLOCK
                end = min(self.start + BLOCK, LENGTH) - 1
                request = urllib.request.Request(URL, headers={"Range": f"bytes={self.start}-{end}"})
                with urllib.request.urlopen(request, timeout=60) as response:
                    if response.status != 206:
                        raise RuntimeError(f"Expected partial response, got {response.status}")
                    self.data = response.read()
            offset = self.pos - self.start
            data = self.data[offset:offset + length]
            if not data:
                raise EOFError("Remote archive ended unexpectedly")
            result.extend(data)
            self.pos += len(data)
            length -= len(data)
        return bytes(result)


with zipfile.ZipFile(RemoteFile()) as archive:
    for member in archive.infolist():
        if "macos" in member.filename.lower():
            print(member.filename, "compressed", member.compress_size, "bytes; extracted", member.file_size, "bytes")
    if "--extract" in sys.argv:
        with archive.open("templates/macos.zip") as source, open("output/foxtrot-core-split/macos.zip", "wb") as target:
            shutil.copyfileobj(source, target, 1024 * 1024)
        print("Official macOS template extracted and CRC verified.")
