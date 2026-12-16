"""Carregamento e limpeza dos dados, compartilhados por todos os notebooks.

Uso:
    from comum import carregar, VARS, PAR, N_T
    df = carregar()
"""
from pathlib import Path

import pandas as pd

ARQUIVO = Path(__file__).parent / 'ndt_tests_corrigido.csv'

# Par escolhido para a modelagem (Parte 1) e o teste de hipótese (Parte 2)
PAR = ['client13', 'client06']

# Número de pacotes por teste assumido para converter a fração de perda em contagem (seção 4.2)
N_T = 1000

BRUTAS = ['download_throughput_bps', 'rtt_download_sec', 'upload_throughput_bps',
          'rtt_upload_sec', 'packet_loss_percent']

VARS = {
    'down_mbps':   'Throughput download (Mbps)',
    'up_mbps':     'Throughput upload (Mbps)',
    'rtt_down_ms': 'RTT download (ms)',
    'rtt_up_ms':   'RTT upload (ms)',
    'perda_frac':  'Fração de perda',
}


def carregar(arquivo=ARQUIVO):
    """Lê o CSV, marca valores inválidos como NaN e cria colunas em unidades legíveis.

    - Valores negativos (-1, -0.001) são códigos de falha do NDT: só a célula inválida
      vira NaN; o resto do teste é mantido.
    - Dados ordenados por tempo (necessário para a divisão treino/teste cronológica).
    """
    df = pd.read_csv(arquivo)
    df[BRUTAS] = df[BRUTAS].mask(df[BRUTAS] < 0)
    df['timestamp'] = pd.to_datetime(df['timestamp'], utc=True)
    df = df.sort_values('timestamp').reset_index(drop=True)

    df['down_mbps'] = df['download_throughput_bps'] / 1e6
    df['up_mbps'] = df['upload_throughput_bps'] / 1e6
    df['rtt_down_ms'] = df['rtt_download_sec'] * 1000
    df['rtt_up_ms'] = df['rtt_upload_sec'] * 1000
    df['perda_frac'] = df['packet_loss_percent'] / 100
    df['perda_cont'] = (df['perda_frac'] * N_T).round()   # pacotes perdidos em N_T enviados
    return df
