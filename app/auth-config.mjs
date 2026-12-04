export function validateConfig(rawUrl, rawKey) {
 const key=(rawKey||'').trim();
 if(!rawUrl?.trim() || !key) throw new Error('Configuração ausente: confira as duas variáveis públicas na Vercel e publique novamente.');
 let url; try {url=new URL(rawUrl.trim());} catch {throw new Error('URL do Supabase inválida.');}
 if(url.protocol!=='https:' || !/^[a-z0-9]+\.supabase\.co$/.test(url.hostname) || url.username || url.password || url.port || url.search || url.hash || !['/','/rest/v1','/rest/v1/'].includes(url.pathname)) throw new Error('Use a URL HTTPS do projeto Supabase, sem caminhos adicionais.');
 if(!/^sb_publishable_[A-Za-z0-9_-]+$/.test(key)) throw new Error('Use a Publishable Key do mesmo projeto, começando com sb_publishable_. Nunca use uma chave secreta.');
 return {url:url.origin,key};
}
export function authMessage(err) {
 const code=err?.code; const msg=String(err?.message||'');
 if(err?.status===401 || /invalid api key/i.test(msg)) return 'Chave pública rejeitada (401). Confira se a URL e a Publishable Key pertencem ao mesmo projeto e faça Redeploy.';
 if(code==='over_email_send_rate_limit'||code==='over_request_rate_limit'||err?.status===429) return 'Limite temporário de solicitações. Aguarde antes de tentar novamente.';
 if(code==='email_not_confirmed') return 'Confirme seu e-mail antes de entrar.';
 if(code==='invalid_credentials') return 'E-mail ou senha incorretos.';
 if(code==='signup_disabled') return 'Cadastro desabilitado no Supabase.';
 if(code==='weak_password') return 'Senha não atende aos requisitos de segurança.';
 if(code==='user_already_exists') return 'Conta já cadastrada. Tente entrar ou recuperar a senha.';
 if(/sending.*email/i.test(msg)) return 'Falha no envio do e-mail. Confira a configuração de e-mail do Supabase.';
 if(/fetch|network/i.test(msg)) return 'Falha de comunicação. Confira a conexão e a URL do projeto.';
 return `Não foi possível concluir${typeof err?.status==='number'?' (HTTP '+err.status+')':''}${typeof code==='string'&&/^[a-z0-9_]+$/.test(code)?' ['+code+']':''}.`;
}
