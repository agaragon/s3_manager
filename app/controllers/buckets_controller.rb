class BucketsController < ApplicationController
  before_action :require_aws_auth

  def index
    @buckets = s3_service.list_buckets
  rescue => e
    flash[:alert] = e.message
    @buckets = []
  end

  def show
    bucket_name = params[:id]
    session[:current_bucket_name] = bucket_name
    redirect_to bucket_files_path(bucket_name)
  end

  private

  def require_aws_auth
    unless aws_authenticated?
      redirect_to root_path, alert: 'Please authenticate with AWS first'
    end
  end

  def aws_authenticated?
    session[:aws_access_key_id].present? && session[:aws_secret_access_key].present?
  end

  def s3_service
    @s3_service ||= S3Service.new(
      session[:aws_access_key_id],
      session[:aws_secret_access_key],
      session[:aws_region] || 'us-east-1'
    )
  end
end

