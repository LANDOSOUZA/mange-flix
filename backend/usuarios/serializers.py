from django.contrib.auth.models import User
from rest_framework import serializers


class CadastroSerializer(serializers.ModelSerializer):
    # write_only pra senha nunca voltar na resposta da API
    password = serializers.CharField(write_only=True, min_length=4)

    class Meta:
        model = User
        fields = ["id", "username", "password", "email"]

    def validate_username(self, value):
        if User.objects.filter(username=value).exists():
            raise serializers.ValidationError("Esse nome de usuário já está em uso.")
        return value

    def create(self, validated_data):
        # create_user cuida do hash da senha (nunca salva em texto puro)
        return User.objects.create_user(**validated_data)
