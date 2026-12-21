# frozen_string_literal: true

require "bcrypt"

password_hash = BCrypt::Password.create("password")

accounts = {
  ana: { name: "Ana Souza", telegram: "ana_jam", skills: ["code", "game_design"] },
  bia: { name: "Bia Lima", telegram: "bia_pixel", skills: ["art"] },
  caio: { name: "Caio Mendes", telegram: "caio_sfx", skills: ["audio"] },
  davi: { name: "Davi Rocha", telegram: nil, skills: ["code"] },
  eva: { name: "Eva Martins", telegram: "eva_escreve", skills: ["writing", "game_design"] },
  fabio: { name: "Fábio Nunes", telegram: "fabio_dev", skills: ["code", "art"] },
  gabi: { name: "Gabi Torres", telegram: "gabi_gd", skills: ["game_design", "writing"] }
}.to_h do |key, attributes|
  account = Account.create_with(name: attributes[:name], telegram: attributes[:telegram], password_hash:,
                                status: :verified).find_or_create_by!(email: "#{key}@jamtastic.test")
  attributes[:skills].each { |skill| account.known_skills.find_or_create_by!(skill:) }
  [key, account]
end

events = {
  past: { name: "Jam de Outono", starts_at: 3.months.ago.beginning_of_day,
          ends_at: 3.months.ago.beginning_of_day + 3.days,
          description: "A jam de outono, já encerrada.", theme: "Ciclos" },
  current: { name: "Jam de Verão", starts_at: 1.day.ago.beginning_of_day, ends_at: 2.days.from_now.end_of_day,
             description: "A jam acontecendo agora, com 72 horas para fazer um jogo.", theme: "Maré alta" }
}.transform_values do |attributes|
  Event.find_or_initialize_by(name: attributes[:name]).tap { |event| event.update!(attributes.except(:name)) }
end

teams = [
  { name: "Pixel Pirates", event: :current, owner: :ana, approve: true, skills: ["art", "audio"],
    description: "Um jogo de piratas em pixel art, feito na Godot. Já temos a programação; " \
                 "falta quem desenhe os navios e faça a trilha sonora.",
    members: [:davi], pending: [:bia, :caio] },
  { name: "Bardos do Byte", event: :past, owner: :eva, approve: false, skills: ["code"],
    description: "Narrativa interativa com escolhas que mudam o final. Procuramos quem programe em Ink ou Twine.",
    members: [:ana, :gabi], pending: [] },
  { name: "Lua de Papel", event: :current, owner: :fabio, approve: true, skills: ["writing", "audio"],
    description: "Plataforma 2D com cenário recortado em papel. Queremos uma história curta e efeitos sonoros.",
    members: [], pending: [:ana] },
  { name: "Café com Bugs", event: :past, owner: :davi, approve: false, closed: true, skills: ["game_design", "art"],
    description: "Time de programadores procurando alguém que pense nas mecânicas e desenhe os personagens.",
    members: [:fabio], pending: [] },
  { name: "Ruído Branco", event: :current, owner: :caio, approve: true, skills: ["code", "writing"],
    description: "Jogo de terror só com áudio, para jogar de olhos fechados.",
    members: [], pending: [:eva] },
  { name: "Tropa do Game Design", event: :current, owner: :gabi, approve: false, skills: [],
    description: "Ainda sem ideia fechada: vamos decidir o tema juntos no começo da jam. Todo mundo é bem-vindo!",
    members: [:bia], pending: [] }
]

teams.each do |attributes|
  team = Team.find_or_initialize_by(name: attributes[:name])
  team.update!(event: events[attributes[:event]], description: attributes[:description],
               approve_new_members: attributes[:approve], closed: attributes.fetch(:closed, false))
  attributes[:skills].each { |skill| team.needed_skills.find_or_create_by!(skill:) }
  team.team_members.create_with(kind: :admin, approved: true).find_or_create_by!(account: accounts[attributes[:owner]])
  attributes[:members].each do |key|
    team.team_members.create_with(kind: :member, approved: true).find_or_create_by!(account: accounts[key])
  end
  attributes[:pending].each do |key|
    team.team_members.create_with(kind: :member, approved: false).find_or_create_by!(account: accounts[key])
  end
end
