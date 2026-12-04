'use client';
import { useEffect, useState, type FormEvent } from 'react';
import { createClient, type Session, type SupabaseClient } from '@supabase/supabase-js';
import { validateConfig, authMessage } from './auth-config.mjs';
type Mode = 'login' | 'signup' | 'forgot' | 'reset';
export default function Home() {
 const [client,setClient]=useState<SupabaseClient|null>(null);
 const [session,setSession]=useState<Session|null>(null);
 const [mode,setMode]=useState<Mode>('login');
 const [ready,setReady]=useState(false); const [busy,setBusy]=useState(false);
 const [email,setEmail]=useState(''); const [name,setName]=useState(''); const [password,setPassword]=useState('');
 const [configError,setConfigError]=useState('');
 const [message,setMessage]=useState(''); const [error,setError]=useState(false);
 useEffect(()=>{
  let db:SupabaseClient;
  try {const {url,key}=validateConfig(process.env.NEXT_PUBLIC_SUPABASE_URL,process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY);db=createClient(url,key);} catch (err) {setConfigError(err instanceof Error?err.message:'Configuração inválida.');setReady(true);return;}
  setClient(db);
  const {data:{subscription}}=db.auth.onAuthStateChange((event,current)=>{setSession(current);if(event==='PASSWORD_RECOVERY')setMode('reset');setReady(true);});
  return ()=>subscription.unsubscribe();
 },[]);
 function change(next:Mode){setMode(next);setPassword('');setMessage('');setError(false);}
 async function submit(e:FormEvent<HTMLFormElement>){e.preventDefault();if(!client||busy)return;setBusy(true);setMessage('');setError(false);
  try {
   const redirectTo=window.location.origin;
   if(mode==='signup'){const {error}=await client.auth.signUp({email:email.trim(),password,options:{data:{display_name:name.trim()},emailRedirectTo:redirectTo}});if(error)throw error;setMessage('Confira seu e-mail para confirmar o cadastro.');}
   else if(mode==='forgot'){const {error}=await client.auth.resetPasswordForEmail(email.trim(),{redirectTo});if(error)throw error;setMessage('Se a conta existir, você receberá instruções por e-mail.');}
   else if(mode==='reset'){const {error}=await client.auth.updateUser({password});if(error)throw error;change('login');setMessage('Senha atualizada.');}
   else {const {error}=await client.auth.signInWithPassword({email:email.trim(),password});if(error)throw error;}
   setPassword('');
  } catch (err) {setError(true);setMessage(authMessage(err));} finally {setBusy(false);}
 }
 async function logout(){if(!client||busy)return;setBusy(true);try{const {error}=await client.auth.signOut();if(error)throw error;change('login');}catch{setError(true);setMessage('Não foi possível sair. Tente novamente.');}finally{setBusy(false);}}
 return <main><header><span className="logo">F</span><div><strong>App Financeiro</strong><small>Seu dinheiro, com clareza.</small></div></header>
 {!ready?<section className="panel" role="status">Carregando…</section>:session&&mode!=='reset'?<><section className="panel"><span className="eyebrow">VISÃO GERAL</span><h1>Olá, {String(session.user.user_metadata?.display_name||'bem-vindo')}</h1><p>Seu espaço financeiro está pronto para a próxima etapa.</p><div className="balance"><small>Saldo disponível</small><h2>Não cadastrado</h2><p>As contas e movimentações serão habilitadas na próxima versão.</p></div></section><section className="panel"><h2>Meu perfil</h2><p>{session.user.email}</p><button disabled={busy} onClick={logout}>Sair da conta</button></section></>:<section className="panel"><span className="eyebrow">ACESSO SEGURO</span><h1>{{login:'Entrar',signup:'Criar conta',forgot:'Recuperar senha',reset:'Nova senha'}[mode]}</h1><form onSubmit={submit}>
 {mode==='signup'&&<label>Nome<input required maxLength={100} autoComplete="name" value={name} onChange={e=>setName(e.target.value)}/></label>}
 {mode!=='reset'&&<label>E-mail<input required type="email" autoComplete="email" value={email} onChange={e=>setEmail(e.target.value)}/></label>}
 {mode!=='forgot'&&<label>{mode==='reset'?'Nova senha':'Senha'}<input required type="password" minLength={mode==='login'?1:8} autoComplete={mode==='login'?'current-password':'new-password'} value={password} onChange={e=>setPassword(e.target.value)}/></label>}
 {mode!=='login'&&mode!=='forgot'&&<small>Use pelo menos 8 caracteres na senha.</small>}
 <button type="submit" disabled={busy||!client}>{busy?'Aguarde…':{login:'Entrar',signup:'Cadastrar',forgot:'Enviar instruções',reset:'Salvar senha'}[mode]}</button></form>
 {mode==='login'?<div className="links"><button className="link" onClick={()=>change('signup')}>Criar conta</button><button className="link" onClick={()=>change('forgot')}>Esqueci a senha</button></div>:mode!=='reset'&&<button className="link" onClick={()=>change('login')}>Voltar ao login</button>}</section>}
 {configError&&<p className="error" role="alert">{configError}</p>}
 {message&&<p className={error?'error':'notice'} role={error?'alert':'status'}>{message}</p>}<footer>Versão 0.1.1 · Ambiente de testes</footer></main>;
}
