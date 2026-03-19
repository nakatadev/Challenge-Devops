const express = require('express');

const app = express();

app.get('/health', (req, res) => {
  res.status(200).json({
        status: 'Ok',
        mensagem: 'Servidor rodando',
        ambiente: 'Teste',
    });
});

const PORT = process.env.PORT || 8080;

app.listen(PORT, () => {
  console.log(`Servidor funcionando na porta ${PORT}`);
});


