from django.db import models


class Filme(models.Model):
    """
    Representa um filme do catálogo da Mange Flix.

    Os campos espelham o JSON de referência do professor
    (https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json),
    que usa "nome", "imagem", "duração", "ano de lançamento" e "nota".
    """

    titulo = models.CharField(max_length=200)
    imagem_url = models.URLField(max_length=500)
    # Mantido como texto porque a fonte original não é um número puro
    # de minutos (ex: "2 horas", "2.3 horas").
    duracao = models.CharField(max_length=50)
    ano_lancamento = models.PositiveIntegerField()
    nota = models.DecimalField(max_digits=3, decimal_places=1)

    def __str__(self):
        return self.titulo
