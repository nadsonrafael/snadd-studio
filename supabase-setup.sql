-- Executar no SQL Editor do Supabase

-- Tabela de perfis (estende o auth.users)
CREATE TABLE profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE,
  nome TEXT,
  empresa TEXT,
  nicho TEXT DEFAULT 'geral',
  plano TEXT DEFAULT 'starter',
  creditos INTEGER DEFAULT 30,
  tom_de_voz TEXT DEFAULT 'amigavel',
  palavras_proibidas TEXT[],
  cor_primaria TEXT DEFAULT '#1a56db',
  instagram TEXT,
  facebook TEXT,
  linkedin TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  PRIMARY KEY (id)
);

-- Tabela de posts gerados
CREATE TABLE posts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  titulo TEXT,
  legenda TEXT,
  hashtags TEXT[],
  status TEXT DEFAULT 'rascunho',
  redes TEXT[],
  agendado_para TIMESTAMP WITH TIME ZONE,
  publicado_em TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela de conversas do Rafa
CREATE TABLE conversas_rafa (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  mensagem TEXT,
  resposta TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela de base de conhecimento (admin)
CREATE TABLE knowledge_base (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  categoria TEXT,
  titulo TEXT,
  conteudo TEXT,
  ativo BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Inserir conhecimento inicial do Rafa
INSERT INTO knowledge_base (categoria, titulo, conteudo) VALUES
('algoritmos', 'Instagram 2025', 'Instagram prioriza Reels com audio original, conteudo que gera salvamentos e contas com alta interacao nas primeiras 24h.'),
('horarios', 'Melhores horarios por nicho', 'Saude: 6h-8h e 19h-21h. Alimentacao: 11h-12h e 18h-19h. Fitness: 5h30-7h e 18h-20h. B2B: 8h-9h e 12h-13h.'),
('formatos', 'Formatos que mais performam', 'Carrossel: +2.3x salvamentos. Reels ate 30s: maior alcance organico. Stories com enquete: +40% interacao.'),
('copywriting', 'Gatilhos mentais', 'Use prova social, especificidade numerica (5 dias > alguns dias), CTA direto e pergunta no final.'),
('tendencias', 'Tendencias 2025', 'IA generativa para conteudo cresce 340% entre PMEs. UGC supera anuncios em confianca. Short-form video = 73% do tempo nas redes.');

-- Row Level Security (cada usuario so ve seus dados)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversas_rafa ENABLE ROW LEVEL SECURITY;

-- Politicas de acesso
CREATE POLICY "Users can view own profile" ON profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON profiles FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can view own posts" ON posts FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own posts" ON posts FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own posts" ON posts FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own posts" ON posts FOR DELETE USING (auth.uid() = user_id);

CREATE POLICY "Users can view own conversations" ON conversas_rafa FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own conversations" ON conversas_rafa FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Knowledge base publica para leitura
CREATE POLICY "Anyone can read knowledge" ON knowledge_base FOR SELECT USING (ativo = true);

-- Funcao para criar perfil automaticamente ao registrar
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, nome, empresa)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'nome',
    NEW.raw_user_meta_data->>'empresa'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger para criar perfil automaticamente
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();
