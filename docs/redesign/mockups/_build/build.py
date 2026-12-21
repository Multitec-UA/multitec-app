import os, sys
sys.path.insert(0, os.path.dirname(__file__))
import s1, s2, s3, s4
OUT = os.path.join(os.path.dirname(__file__), "..")
L, LD = ["light"], ["light", "dark"]
SCREENS = [
 ("01A-suscripciones-home", s1.v01A, LD), ("01B-suscripciones-home", s1.v01B, LD), ("01C-suscripciones-home", s1.v01C, LD),
 ("02-home-states", s1.v02_grid, L), ("02b-claude-states", s1.v02b, L),
 ("03-cuota-gestionar", s2.v03, LD), ("04-renovar", s2.v04, L), ("04b-renovacion-automatica", s2.v04b, L),
 ("05-pagar-tarjeta", s2.v05, L), ("06-cancelar", s2.v06, L), ("06b-cancelar-confirmar", s2.v06b, L), ("06c-cancelada", s2.v06c, L), ("07-unirse", s2.v07, L),
 ("08-claude-gestionar", s3.v08, L), ("09-claude-solicitar", s3.v09, L), ("10-claude-cancelar", s3.v10, L), ("10b-claude-cancelar-confirmar", s3.v10b, L),
 ("11-agenda", s3.v11, L), ("12-servicios", s3.v12, LD), ("13-minecraft", s3.v13, L), ("14-yo", s3.v14, L),
 ("15-junta", s3.v15, L), ("16-bottom-nav", s3.v16, L),
 ("17-avisos", s4.v17, L), ("18-sin-conexion-error", s4.v18, L), ("19-mi-solicitud", s4.v19, L),
]
if __name__ == "__main__":
    for name, fn, themes in SCREENS:
        open(os.path.join(OUT, name + ".html"), "w").write(fn("light"))
    with open(os.path.join(OUT, "_build", "manifest.txt"), "w") as f:
        for name, fn, themes in SCREENS:
            for t in themes: f.write(f"{name} {t}\n")
    print(len(SCREENS), "html files")
