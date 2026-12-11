# Pipeline de Dados: da limpeza à história – Grupo 7 (Games)

Projeto Final de Data Science (3ª VA) – Engenharia de Software, UniEVANGÉLICA
Turma B · Prof. William Pereira dos Santos Júnior

## Tema

Games. No trabalho de limpeza de dados nós arrumamos a tabela da Wikipédia com os jogos mais vendidos da história. Agora buscamos ir além da lista: juntamos esses dados com os consoles mais vendidos e com uma base de vendas do Kaggle para entender quem realmente manda nesse mercado de games, e se as fontes contam a mesma história.

## Pergunta-guia

**Que plataformas e editoras dominam os mais vendidos? O ranking da Wikipédia bate com o do Kaggle?**

## Integrantes

- Dalton Neias de Carvalho Junior
- Enzo Eduardo de Paula Lima
- Gustavo Marques dos Santos
- Igor Brandão Miranda

## Fontes de dados

| Fonte | Papel | Publicador | Link | Data da coleta | Formato | Arquivo |
|---|---|---|---|---|---|---|
| List of best-selling video games | Principal | Wikipédia | [link](https://en.wikipedia.org/wiki/List_of_best-selling_video_games) | 03/12/2026 | HTML (tabela lida com `read_html`) | `dados/brutos/wikipedia_jogos_mais_vendidos.html` |
| List of best-selling game consoles | Nova 1 | Wikipédia | [link](https://en.wikipedia.org/wiki/List_of_best-selling_game_consoles) | 03/12/2026 | HTML (tabela lida com `read_html`) | `dados/brutos/wikipedia_consoles_mais_vendidos.html` |
| Video Game Sales (vgsales.csv) | Nova 2 | Kaggle (gregorut), dados do VGChartz | [link](https://www.kaggle.com/datasets/gregorut/videogamesales) | 03/12/2026 | CSV | `dados/brutos/vgsales.csv` |

## Como rodar o projeto

Testado no Linux e no Windows com Python 3.11.

### 1. Clonar o repositório

```bash
git clone https://github.com/DaltonJunior/projeto-grupo07.git
cd projeto-grupo07
```

### 2. Preparar o ambiente

O projeto usa um ambiente virtual (`.venv`), que é uma pasta com um Python só do projeto. Assim as bibliotecas são instaladas sem mexer no Python do computador.

#### Linux

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Se o primeiro comando der erro de `ensurepip`, instale o pacote do sistema antes: `sudo apt install python3-venv`.

#### Windows

No PowerShell, dentro da pasta do projeto:

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### 3. (Opcional) Baixar de novo as páginas da Wikipédia

Os dados brutos já estão em `dados/brutos/`, então este passo só é necessário para atualizar a coleta:

```bash
python coleta_dados.py
```

O `vgsales.csv` precisa ser baixado manualmente no Kaggle, porque o site exige login.

### 4. Rodar os notebooks

Abra o Jupyter com `jupyter notebook` (com o ambiente ativo) ou abra a pasta no VS Code. No VS Code, basta abrir o notebook e escolher o kernel `.venv` no canto superior direito.

Rode os notebooks na ordem, com **Restart & Run All**:

1. `notebooks/01_extracao_integracao.ipynb`
2. `notebooks/02_etl_sql.ipynb`
3. `notebooks/03_eda_visualizacao.ipynb`

## Vídeo do pitch

Link do vídeo (Google Drive): https://drive.google.com/file/d/18eBajMs9Ds92irgWI7ilyxwrkWIbWm_P/view?usp=sharing

O link também está em `docs/pitch_video.md`, e os slides usados no vídeo estão em `docs/pitch_slides.pdf`.
