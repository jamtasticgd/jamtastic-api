# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Authentication" do
  describe "POST /auth/create-account" do
    context "when the data is valid" do
      let(:params) do
        { email: "ana@example.com", password: "password1", name: "Ana", telegram: "ana", skills: ["code", "art"] }
      end

      it "creates an unverified account with its skills" do
        post "/auth/create-account", params: params.to_json, headers: json_headers

        account = Account.includes(:known_skills).find_by!(email: "ana@example.com")
        expect([account.status, account.name, account.telegram, account.skills.sort])
          .to eq(["unverified", "Ana", "ana", ["art", "code"]])
      end

      it "emails a verification link to the frontend" do
        post "/auth/create-account", params: params.to_json, headers: json_headers
        perform_enqueued_jobs

        expect(ActionMailer::Base.deliveries.last.body.encoded)
          .to include("#{Rails.configuration.x.frontend_url}/verify-account?key=")
      end
    end

    context "when the mail server rejects the login" do
      let(:params) { { email: "ana@example.com", password: "password1", name: "Ana", skills: [] } }

      before do
        rejection = Net::SMTPAuthenticationError.new(Net::SMTP::Response.parse("535 5.7.8 authentication failed"))
        allow(RodauthMailer).to receive(:deliver_mail).and_raise(rejection)
      end

      it "creates the account and retries the email later" do
        post "/auth/create-account", params: params.to_json, headers: json_headers
        perform_enqueued_jobs

        expect([response.status, Account.exists?(email: "ana@example.com"), enqueued_jobs.pluck("job_class")])
          .to eq([200, true, ["MailDeliveryJob"]])
      end
    end

    context "when the name is blank" do
      it "returns the error on the name field" do
        post "/auth/create-account", params: { email: "ana@example.com", password: "password1", name: "" }.to_json,
                                     headers: json_headers

        expect(response.parsed_body["field-error"]).to eq(["name", "não pode ficar em branco"])
      end
    end

    context "when a skill doesn't exist" do
      it "returns the error on the skills field" do
        post "/auth/create-account",
             params: { email: "ana@example.com", password: "password1", name: "Ana", skills: ["nope"] }.to_json,
             headers: json_headers

        expect(response.parsed_body["field-error"].first).to eq("skills")
      end
    end
  end

  describe "POST /auth/verify-account" do
    context "when the key comes from the verification email" do
      before do
        post "/auth/create-account", params: { email: "ana@example.com", password: "password1", name: "Ana" }.to_json,
                                     headers: json_headers
        perform_enqueued_jobs
      end

      it "verifies the account and logs it in" do
        link = ActionMailer::Base.deliveries.last.body.encoded[/http\S+/]
        key = Rack::Utils.parse_query(URI(link).query)["key"]

        post "/auth/verify-account", params: { key: }.to_json, headers: json_headers

        expect([Account.find_by!(email: "ana@example.com").status, response.parsed_body.keys])
          .to match(["verified", include("access_token", "refresh_token")])
      end
    end
  end

  describe "POST /auth/login" do
    context "when the account was created by Devise" do
      before { create(:account, email: "ana@example.com", password_hash: BCrypt::Password.create("secret123")) }

      it "logs in with the old password" do
        post "/auth/login", params: { email: "ANA@example.com", password: "secret123" }.to_json, headers: json_headers

        expect(response.parsed_body.keys).to include("access_token", "refresh_token")
      end
    end

    context "when the password is wrong" do
      before { create(:account, email: "ana@example.com") }

      it "returns the error on the password field" do
        post "/auth/login", params: { email: "ana@example.com", password: "wrong-password" }.to_json,
                            headers: json_headers

        expect(response.parsed_body["field-error"]).to eq(["password", "e-mail ou senha incorretos"])
      end
    end

    context "when the account is unverified" do
      before { create(:account, :unverified, email: "ana@example.com") }

      it "refuses the login" do
        post "/auth/login", params: { email: "ana@example.com", password: "password" }.to_json, headers: json_headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "POST /auth/jwt-refresh" do
    context "when the access token expired" do
      it "returns new tokens" do
        post "/auth/login", params: { email: create(:account).email, password: "password" }.to_json,
                            headers: json_headers
        tokens = response.parsed_body
        headers = json_headers.merge("Authorization" => "Bearer #{tokens["access_token"]}")

        travel 2.hours do
          post "/auth/jwt-refresh", params: { refresh_token: tokens["refresh_token"] }.to_json, headers: headers
        end

        expect(response.parsed_body.keys).to include("access_token", "refresh_token")
      end
    end

    context "when the refresh token was already used" do
      it "refuses it" do
        post "/auth/login", params: { email: create(:account).email, password: "password" }.to_json,
                            headers: json_headers
        tokens = response.parsed_body
        headers = json_headers.merge("Authorization" => "Bearer #{tokens["access_token"]}")
        post "/auth/jwt-refresh", params: { refresh_token: tokens["refresh_token"] }.to_json, headers: headers

        post "/auth/jwt-refresh", params: { refresh_token: tokens["refresh_token"] }.to_json, headers: headers

        expect(response).to have_http_status(:bad_request)
      end
    end
  end

  describe "POST /auth/change-password" do
    context "when the current password is wrong" do
      let(:headers) { login_as(create(:account)) }

      it "returns the error on the password field" do
        post "/auth/change-password", params: { password: "wrong-password", new_password: "novasenha99" }.to_json,
                                      headers: headers

        expect(response.parsed_body["field-error"]).to eq(["password", "senha atual incorreta"])
      end
    end
  end

  describe "POST /auth/verify-account-resend" do
    context "when the account was left unconfirmed by Devise" do
      before do
        account = create(:account, :unverified, email: "bob@example.com")
        ActiveRecord::Base.connection.execute(<<~SQL.squish)
          INSERT INTO account_verification_keys (id, key, email_last_sent)
          VALUES ('#{account.id}', 'legacy-key', now() - interval '1 day')
        SQL
      end

      it "emails a new verification link" do
        post "/auth/verify-account-resend", params: { email: "bob@example.com" }.to_json, headers: json_headers
        perform_enqueued_jobs

        expect(ActionMailer::Base.deliveries.last.to).to eq(["bob@example.com"])
      end
    end
  end

  describe "POST /auth/reset-password-request" do
    context "when no account has the email" do
      it "responds with success without sending anything" do
        post "/auth/reset-password-request", params: { email: "nobody@example.com" }.to_json, headers: json_headers

        expect([response.status, enqueued_jobs.size]).to eq([200, 0])
      end
    end
  end
end
