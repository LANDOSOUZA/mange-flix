from rest_framework import generics

from .models import Filme
from .serializers import FilmeSerializer


class FilmeListView(generics.ListAPIView):
    """
    GET /api/filmes/

    Lista os filmes do catálogo. Exige um token JWT válido no header
    Authorization: Bearer <token> (herdado de DEFAULT_PERMISSION_CLASSES
    em settings.py), já que só se chega aqui depois do login.
    """

    queryset = Filme.objects.all().order_by("titulo")
    serializer_class = FilmeSerializer
