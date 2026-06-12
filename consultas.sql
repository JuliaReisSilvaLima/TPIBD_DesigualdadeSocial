-- Consulta 1: Estrutura das Tabelas
SELECT table_name AS tabela, column_name AS atributo, data_type AS tipo_de_dado FROM information_schema.columns WHERE table_name IN ('desigualdade', 'localidade') ORDER BY table_name, column_name;
-- Consulta 2: Contagem de Registros e Distintos
SELECT 'desigualdade' AS tabela, COUNT(*) AS total_registros, COUNT(DISTINCT ano) AS anos_distintos, COUNT(DISTINCT id) AS localidades_distintas FROM desigualdade UNION ALL SELECT 'localidade', COUNT(*), COUNT(DISTINCT ano), COUNT(DISTINCT id) FROM localidade;
-- Consulta 3: Perfil da Variável Gini
SELECT ano, ROUND(AVG(gini), 4) AS media_gini, MIN(gini) AS gini_minimo, MAX(gini) AS gini_maximo FROM desigualdade GROUP BY ano ORDER BY ano;
-- Consulta 4: Perfil de Valores e Variáveis Demográficas
SELECT ano, MAX(pop_t) AS populacao_maxima, ROUND(AVG(tmi_t), 2) AS media_nacional_tmi, ROUND(AVG(ie60), 2) AS media_nacional_ie60 FROM localidade WHERE ano IN (2018, 2021, 2024) GROUP BY ano ORDER BY ano;
-- Consulta 5: Verificação de Registros Faltantes (JOIN)
SELECT l.ano, COUNT(l.id) AS total_localidades_esperadas, COUNT(d.gini) AS localidades_com_gini_preenchido, COUNT(l.id) - COUNT(d.gini) AS registros_faltantes FROM localidade l LEFT JOIN desigualdade d ON l.id = d.id AND l.ano = d.ano WHERE l.ano IN (2018, 2021, 2024) GROUP BY l.ano ORDER BY l.ano;
-- Consulta 6: Verificação de Dados Duplicados
SELECT 'localidade' AS tabela, id, ano, COUNT(*) AS quantidade FROM localidade GROUP BY id, ano HAVING COUNT(*) > 1 UNION ALL SELECT 'desigualdade' AS tabela, id, ano, COUNT(*) AS quantidade FROM desigualdade GROUP BY id, ano HAVING COUNT(*) > 1;
-- Consulta 7: Verificação de Valores Fora do Limite (Inconsistências)
SELECT 'desigualdade' AS tabela, id, ano, 'Gini fora do limite' AS tipo_inconsistencia FROM desigualdade WHERE gini < 0 OR gini > 1 UNION ALL SELECT 'localidade' AS tabela, id, ano, 'Valores demográficos negativos' AS tipo_inconsistencia FROM localidade WHERE tmi_t < 0 OR pop_t < 0 OR ie60 < 0;
-- Consulta 8: Verificação de Valores Nulos (Ausentes)
SELECT 'desigualdade' AS tabela, id, ano, 'Valor de Gini ausente' AS problema FROM desigualdade WHERE gini IS NULL UNION ALL SELECT 'localidade' AS tabela, id, ano, 'Indicador demográfico ausente' AS problema FROM localidade WHERE pop_t IS NULL OR tmi_t IS NULL OR ie60 IS NULL;
-- Consulta 9: Padronização de Códigos (Data Cleaning)
(SELECT DISTINCT 'desigualdade' AS tabela, id AS id_original, LPAD(CAST(id AS VARCHAR), 2, '0') AS codigo_localidade_padronizado FROM desigualdade ORDER BY id LIMIT 3) UNION ALL (SELECT DISTINCT 'localidade' AS tabela, id AS id_original, LPAD(CAST(id AS VARCHAR), 2, '0') AS codigo_localidade_padronizado FROM localidade ORDER BY id LIMIT 3);
-- Consulta 10: Criação e Atualização do Atributo Derivado (Categoria de Desigualdade)
ALTER TABLE desigualdade DROP COLUMN IF EXISTS categoria_desigualdade;
ALTER TABLE desigualdade ADD COLUMN categoria_desigualdade VARCHAR(50);
UPDATE desigualdade SET categoria_desigualdade = CASE WHEN gini >= 0.55 THEN 'Muito Alta' WHEN gini >= 0.50 THEN 'Alta' ELSE 'Moderada' END;
SELECT id, ano, gini, categoria_desigualdade AS categoria FROM desigualdade LIMIT 5;
-- Consulta 11: Distribuição das Categorias de Desigualdade por Ano
SELECT ano, categoria_desigualdade, COUNT(*) AS quantidade_estados FROM desigualdade WHERE ano IN (2018, 2021, 2024) GROUP BY ano, categoria_desigualdade ORDER BY ano, quantidade_estados DESC;
-- Consulta 12: Estatísticas de Esperança de Vida (Média, Mínimo e Máximo)
SELECT ano, ROUND(AVG(e0_t), 2) AS media_vida, ROUND(MIN(e0_t), 2) AS min_vida, ROUND(MAX(e0_t), 2) AS max_vida FROM localidade WHERE ano IN (2018, 2021, 2024) GROUP BY ano ORDER BY ano;
-- Consulta 13: Extremos de Desigualdade em 2024 (Maiores e Menores Gini)
(SELECT 'Maiores Gini' AS grupo, id, gini FROM desigualdade WHERE ano = 2024 ORDER BY gini DESC LIMIT 3) UNION ALL (SELECT 'Menores Gini' AS grupo, id, gini FROM desigualdade WHERE ano = 2024 ORDER BY gini ASC LIMIT 3);
-- Consulta 14: Evolução do Índice de Envelhecimento (Média e Desvio Padrão)
SELECT ano, ROUND(AVG(ie60), 2) AS media_env, ROUND(STDDEV(ie60), 2) AS desvio_env FROM localidade WHERE ano IN (2018, 2021, 2024) GROUP BY ano ORDER BY ano;
-- Consulta 15: Integração (JOIN) - População e Média de Gini por Categoria em 2024
SELECT d.categoria_desigualdade, SUM(l.pop_t) AS pop_total, ROUND(AVG(d.gini), 4) AS media_gini FROM desigualdade d INNER JOIN localidade l ON d.id = l.id AND d.ano = l.ano WHERE d.ano = 2024 GROUP BY d.categoria_desigualdade ORDER BY media_gini DESC;
-- Consulta 16: Evolução da Mortalidade Infantil e Gini por Categoria
SELECT d.ano, d.categoria_desigualdade, ROUND(AVG(l.tmi_t), 2) AS media_tmi, ROUND(AVG(d.gini), 4) AS media_gini FROM desigualdade d INNER JOIN localidade l ON d.id = l.id AND d.ano = l.ano WHERE d.ano IN (2018, 2021, 2024) GROUP BY d.ano, d.categoria_desigualdade ORDER BY d.ano, media_tmi DESC;
-- Consulta 17: Top 5 Estados com Maior Mortalidade Infantil em 2024
SELECT l.id AS cod_ibge, l.tmi_t AS mortal_infantil, d.gini, d.categoria_desigualdade FROM localidade l INNER JOIN desigualdade d ON l.id = d.id AND l.ano = d.ano WHERE l.ano = 2024 ORDER BY l.tmi_t DESC LIMIT 5;
-- Consulta 18: Índice de Envelhecimento por Categoria em 2024
SELECT d.categoria_desigualdade, ROUND(AVG(l.ie60), 2) AS media_envelhece, ROUND(MAX(l.ie60), 2) AS max_envelhece FROM desigualdade d INNER JOIN localidade l ON d.id = l.id AND d.ano = l.ano WHERE d.ano = 2024 GROUP BY d.categoria_desigualdade ORDER BY media_envelhece DESC;
-- Consulta 19: Evolução Histórica da Esperança de Vida (Brasil)
SELECT l.ano, ROUND(AVG(l.e0_t), 2) AS media_esp_vida, ROUND(MIN(l.e0_t), 2) AS pior_esp_vida, ROUND(MAX(l.e0_t), 2) AS melhor_esp_vida FROM localidade l WHERE l.ano IN (2018, 2021, 2024) GROUP BY l.ano ORDER BY l.ano;
-- Consulta 20: Dashboard Final Integrado (Comparativo Geral 2024)
SELECT d.categoria_desigualdade, COUNT(d.id) AS qtd_estados, ROUND(AVG(l.e0_t), 2) AS vida_media, ROUND(AVG(l.tmi_t), 2) AS mortalidade, ROUND(AVG(l.ie60), 2) AS envelhecimento FROM desigualdade d INNER JOIN localidade l ON d.id = l.id AND d.ano = l.ano WHERE d.ano = 2024 GROUP BY d.categoria_desigualdade ORDER BY vida_media ASC;