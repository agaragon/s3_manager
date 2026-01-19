class AuthController < ApplicationController
  def new
    redirect_to buckets_path if aws_authenticated?
  end

  def create
    access_key_id = params[:access_key_id]
    secret_access_key = params[:secret_access_key]
    region = params[:region].presence || 'us-east-1'

    begin
      s3_service = S3Service.new(access_key_id, secret_access_key, region)
      s3_service.validate_credentials

      session[:aws_access_key_id] = access_key_id
      session[:aws_secret_access_key] = secret_access_key
      session[:aws_region] = region

      redirect_to buckets_path, notice: 'Successfully authenticated with AWS'
    rescue => e
      flash.now[:alert] = e.message
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session.delete(:aws_access_key_id)
    session.delete(:aws_secret_access_key)
    session.delete(:aws_region)
    session.delete(:current_bucket_name)

    redirect_to root_path, notice: 'Logged out successfully'
  end

  private

  def aws_authenticated?
    session[:aws_access_key_id].present? && session[:aws_secret_access_key].present?
  end
end

