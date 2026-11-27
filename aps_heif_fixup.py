# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

"""
libAPSClient-cmd-jni.so HEIF dlopen fixup for OnePlus 13T (PKX110 16.0.3.501).

Stock keeps libAPSClient-cmd-jni.so in /my_product/lib64 while
libHeifEncoderWrapper.so and libNativeWinBuffExchange.so live in
/system_ext/lib64, so namespace isolation causes dlopen() to fail and
selects the Java-reflection HEIF fallback. Remapping libAPSClient-cmd-jni.so
into /system_ext/lib64 co-locates them and inadvertently activates the native
HEIF path. Rewrite the two NUL-terminated dlopen() filename literals to
preserve stock's Java-reflection fallback.
"""

from hashlib import sha256
from pathlib import Path
from typing import Final


APSCLIENT_STOCK_SHA256: Final = (
    "e1a74914de731b0af122ee715ff46e5520dcabd20db1ba3397ebe072959c7f29"
)
_DLOPEN_TARGETS: Final = (
    (0xD0277, b"libHeifEncoderWrapper.so\x00", b"xibHeifEncoderWrapper.so\x00"),
    (0xD0323, b"libNativeWinBuffExchange.so\x00", b"xibNativeWinBuffExchange.so\x00"),
)


class ApsClientFixupError(RuntimeError):
    pass


def patch_apsclient_heif_selector(
    blob: bytes,
    *,
    expected_sha256: str = APSCLIENT_STOCK_SHA256,
) -> bytes:
    actual_sha256 = sha256(blob).hexdigest()
    if actual_sha256 != expected_sha256:
        raise ApsClientFixupError(
            f"APS client SHA-256 mismatch: expected {expected_sha256}, found {actual_sha256}"
        )

    patched = bytearray(blob)
    for offset, expected, replacement in _DLOPEN_TARGETS:
        end = offset + len(expected)
        if blob[offset:end] != expected:
            found = blob[offset:end]
            raise ApsClientFixupError(
                f"APS client dlopen target mismatch at {offset:#x}: "
                f"expected {expected!r}, found {found!r}"
            )
        patched[offset:end] = replacement

    return bytes(patched)


def patch_apsclient_heif_selector_file(file_path: str) -> None:
    path = Path(file_path)
    path.write_bytes(patch_apsclient_heif_selector(path.read_bytes()))
