// Configuração do banco compartilhado (Supabase).
// Deixe vazio para usar o modo local (dados salvos só no navegador).
// Preencha com a "Project URL" e a chave "anon public" do seu projeto Supabase
// para as quatro lojas compartilharem o mesmo estoque.
// A chave anon é pública por natureza: quem protege os dados é o login + as regras do supabase.sql.
window.ESTOQUE_CONFIG = {
  supabaseUrl: "",
  supabaseAnonKey: ""
};
