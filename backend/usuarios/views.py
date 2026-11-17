from rest_framework import generics, permissions

from .serializers import CadastroSerializer


class CadastroView(generics.CreateAPIView):
    """
    POST /api/usuarios/cadastro/

    Cria um novo usuário. Rota aberta (AllowAny) porque, nesse ponto,
    o usuário ainda não tem token — é a própria rota que vai permitir
    ele se cadastrar para depois fazer login em /api/token/.
    """

    serializer_class = CadastroSerializer
    permission_classes = [permissions.AllowAny]
