// Configuração do banco compartilhado (Supabase).
// Com supabaseAnonKey vazio, o site funciona em modo local (dados salvos só no navegador).
// Cole em supabaseAnonKey a chave "Publishable" do projeto (começa com sb_publishable_).
// Ela é pública por natureza: quem protege os dados é o login + as regras do supabase.sql.
// Nunca coloque aqui uma chave secreta (sb_secret_... ou service_role).
window.ESTOQUE_CONFIG = {
  supabaseUrl: "https://zhphmpamdrsshyimujey.supabase.co",
  supabaseAnonKey: "sb_publishable_flCE21Los2u_WlfrKJb5hw_yimZyVAW"
};
