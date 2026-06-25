class WalletsController < ApplicationController
  before_action :set_wallet, only: %i[ edit update destroy ]

  def index
    @wallets = current_user.wallets.order(:name)
  end

  def new
    @wallet = current_user.wallets.build
  end

  def create
    @wallet = current_user.wallets.build(wallet_params)

    if @wallet.save
      redirect_to wallets_path, notice: "Wallet was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @wallet.update(wallet_params)
      redirect_to wallets_path, notice: "Wallet was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @wallet.destroy
      redirect_to wallets_path, notice: "Wallet was successfully deleted."
    else
      redirect_to wallets_path, alert: @wallet.errors.full_messages.to_sentence
    end
  end

  private
    def set_wallet
      @wallet = current_user.wallets.find(params[:id])
    end

    def wallet_params
      params.require(:wallet).permit(:name, :wallet_type)
    end
end
