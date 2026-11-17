import json
import urllib.request
from decimal import Decimal

from django.core.management.base import BaseCommand

from filmes.models import Filme

URL_FILMES = (
    "https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json"
)


class Command(BaseCommand):
    help = (
        "Importa o catálogo de filmes de referência do professor "
        f"({URL_FILMES}) para o banco de dados. Pode ser rodado mais de "
        "uma vez sem duplicar os filmes (usa o título como chave)."
    )

    def handle(self, *args, **options):
        self.stdout.write(f"Baixando {URL_FILMES} ...")
        with urllib.request.urlopen(URL_FILMES) as resposta:
            dados = json.loads(resposta.read().decode("utf-8"))

        criados = 0
        atualizados = 0

        for item in dados:
            filme, foi_criado = Filme.objects.update_or_create(
                titulo=item["nome"],
                defaults={
                    "imagem_url": item["imagem"],
                    "duracao": item["duração"],
                    "ano_lancamento": int(item["ano de lançamento"]),
                    "nota": Decimal(item["nota"]),
                },
            )
            if foi_criado:
                criados += 1
            else:
                atualizados += 1

        self.stdout.write(
            self.style.SUCCESS(
                f"Importação concluída: {criados} filmes criados, "
                f"{atualizados} atualizados."
            )
        )
