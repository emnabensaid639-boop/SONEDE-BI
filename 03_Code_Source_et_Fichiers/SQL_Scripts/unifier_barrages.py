"""Unifie les 24 feuilles de SituationBarrages.xlsx en UNE table longue, en texte brut.
Aucun nettoyage de valeurs ici (virgules, espaces, sous-totaux, caracteres arabes invisibles) :
tout cela est fait ensuite dans SSIS / SQL. Ce script ne gere que la STRUCTURE
(24 feuilles, 2 dispositions de colonnes, ligne d'en-tete variable).
Usage : python unifier_barrages.py SituationBarrages.xlsx SituationBarrages_Staging.xlsx
"""
import sys
from openpyxl import load_workbook, Workbook

src, dst = sys.argv[1], sys.argv[2]
wb = load_workbook(src)
out = Workbook(); ws = out.active; ws.title = "Staging_Barrages"
HEAD = ["Source_Fichier", "Feuille", "Disposition", "Ligne_Source", "Barrage",
        "Apports_Mois", "Apports_Cumules", "Taux_Remplissage", "Reserve", "Reserve_N1", "Barrage_Arabe"]
ws.append(HEAD)

def txt(v):
    return None if v is None else str(v)

for s in wb.worksheets:
    rows = list(s.iter_rows(values_only=True))
    h = next(i for i, r in enumerate(rows) if r[1] == "BARRAGES")      # ligne d'en-tete (3 ou 4)
    t = next(j for j, c in enumerate(rows[h]) if c and "\u0627\u0644\u0627\u0645\u062a\u0644\u0627\u0621" in str(c))  # colonne du taux (%)
    dispo = "A" if t == 18 else "B"
    for k in range(h + 1, h + 41):                                      # 40 lignes : 36 barrages + 3 S/T + TOTAL
        r = rows[k]
        arabe = r[t + 3]                                                # nom arabe (derniere colonne de la disposition)
        ws.append([txt(rows[h][0]), s.title, dispo, str(k + 1), txt(r[1]),
                   txt(r[3]), txt(r[5]), txt(r[t]), txt(r[t + 1]), txt(r[t + 2]), txt(arabe)])

for row in ws.iter_rows(min_row=2):
    for c in row: c.number_format = "@"
for col, w in zip("ABCDEFGHIJK", [26, 10, 12, 12, 18, 14, 16, 16, 12, 12, 24]):
    ws.column_dimensions[col].width = w
ws.freeze_panes = "A2"
out.save(dst)
print("lignes :", ws.max_row - 1)
