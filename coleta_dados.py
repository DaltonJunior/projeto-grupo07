"""
Coleta dos dados brutos do projeto (Grupo 7 - Games).

Baixa as duas páginas da Wikipédia e salva o HTML original em dados/brutos/.
O vgsales.csv do Kaggle precisa ser baixado manualmente (o site exige login):
https://www.kaggle.com/datasets/gregorut/videogamesales

Como rodar (na raiz do repositório):
    python coleta_dados.py
"""
import datetime
import pathlib

import requests

PASTA = pathlib.Path("dados/brutos")
PASTA.mkdir(parents=True, exist_ok=True)

PAGINAS = {
    "wikipedia_jogos_mais_vendidos.html": "https://en.wikipedia.org/wiki/List_of_best-selling_video_games",
    "wikipedia_consoles_mais_vendidos.html": "https://en.wikipedia.org/wiki/List_of_best-selling_game_consoles",
}

print("Data da coleta:", datetime.date.today().strftime("%d/%m/%Y"))

for nome, url in PAGINAS.items():
    resposta = requests.get(
        url,
        headers={"User-Agent": "Mozilla/5.0 (projeto academico)"},
        timeout=30,
    )
    resposta.raise_for_status()  # para o script se a página não abrir
    (PASTA / nome).write_text(resposta.text, encoding="utf-8")
    print(f"salvo: {nome} ({len(resposta.text):,} caracteres)")

# o CSV do Kaggle não dá para baixar por script sem login, então só conferimos
kaggle = PASTA / "vgsales.csv"
if kaggle.exists():
    print(f"ok: vgsales.csv encontrado ({kaggle.stat().st_size / 1e6:.1f} MB)")
else:
    print("FALTA: baixe o vgsales.csv no Kaggle e coloque em dados/brutos/")
