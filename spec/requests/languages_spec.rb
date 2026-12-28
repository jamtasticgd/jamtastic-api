# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Languages" do
  describe "the X-Locale header" do
    context "when it names a language the API has" do
      it "answers from controllers in that language" do
        get "/skills", headers: json_headers.merge("X-Locale" => "es")

        expect(response.parsed_body["skills"]).to include({ "code" => "code", "name" => "Programación" })
      end

      it "answers from authentication in that language" do
        post "/auth/login", params: { email: "nobody@example.com", password: "password" }.to_json,
                            headers: json_headers.merge("X-Locale" => "en")

        expect(response.parsed_body["field-error"]).to eq(["email", "wrong email or password"])
      end
    end

    context "when the request is throttled" do
      before { allow(Rack::Attack.configuration).to receive(:throttled?).and_return(true) }

      it "answers in that language" do
        post "/auth/login", params: {}.to_json, headers: json_headers.merge("X-Locale" => "en")

        expect([response.status, response.parsed_body["error"]])
          .to eq([429, "Too many attempts. Wait a minute and try again."])
      end
    end

    context "when it names a language the API doesn't have" do
      it "answers in Portuguese" do
        get "/skills", headers: json_headers.merge("X-Locale" => "xx")

        expect(response.parsed_body["skills"]).to include({ "code" => "code", "name" => "Programação" })
      end
    end

    context "when only Accept-Language is sent" do
      it "answers in Portuguese" do
        get "/skills", headers: json_headers.merge("Accept-Language" => "en")

        expect(response.parsed_body["skills"]).to include({ "code" => "code", "name" => "Programação" })
      end
    end
  end

  describe "signing up" do
    let(:params) { { email: "ana@example.com", password: "password1", name: "Ana" } }

    context "when a language is chosen" do
      before do
        post "/auth/create-account", params: params.merge(language: "es").to_json, headers: json_headers
        perform_enqueued_jobs
      end

      it "saves it" do
        expect(Account.find_by!(email: "ana@example.com").language).to eq("es")
      end

      it "sends the verification email in it" do
        email = ActionMailer::Base.deliveries.last

        expect([email.subject, email.body.decoded.force_encoding("UTF-8")])
          .to match(["[Jamtastic] Confirma tu correo", include("¡Hola, Ana!")])
      end
    end

    context "when no language is chosen" do
      it "saves Portuguese" do
        post "/auth/create-account", params: params.to_json, headers: json_headers.merge("X-Locale" => "en")

        expect(Account.find_by!(email: "ana@example.com").language).to eq("pt-BR")
      end
    end

    context "when the language doesn't exist" do
      it "returns the error on the language field" do
        post "/auth/create-account", params: params.merge(language: "xx").to_json, headers: json_headers

        expect([response.status, response.parsed_body["field-error"]])
          .to eq([422, ["language", "não é um idioma disponível"]])
      end
    end
  end

  describe "asking to reset the password" do
    context "when the request comes in another language" do
      it "sends the email in the account's language" do
        account = create(:account, language: "en")

        post "/auth/reset-password-request", params: { email: account.email }.to_json,
                                             headers: json_headers.merge("X-Locale" => "es")
        perform_enqueued_jobs

        expect(ActionMailer::Base.deliveries.last.subject).to eq("[Jamtastic] Reset your password")
      end
    end
  end

  describe "changing the account's language" do
    context "when the language exists" do
      it "saves and returns it" do
        headers = login_as(create(:account))

        patch "/me", params: { account: { language: "en" } }.to_json, headers: headers

        expect(response.parsed_body.dig("account", "language")).to eq("en")
      end
    end

    context "when the language doesn't exist" do
      it "returns the error on the language field" do
        headers = login_as(create(:account))

        patch "/me", params: { account: { language: "xx" } }.to_json, headers: headers

        expect(response.parsed_body["errors"])
          .to eq([{ "field" => "language", "message" => "não está incluído na lista" }])
      end
    end
  end
end
