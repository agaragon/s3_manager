class FilesController < ApplicationController
  before_action :require_aws_auth
  before_action :set_bucket

  def index
    prefix = params[:prefix].to_s
    # Sanitize prefix to prevent path traversal
    prefix = sanitize_prefix(prefix)
    
    result = s3_service.list_objects(@bucket_name, prefix)
    @folders = result[:folders]
    @files = result[:files]
    @current_prefix = result[:prefix]
  rescue => e
    flash[:alert] = e.message
    @folders = []
    @files = []
    @current_prefix = ''
  end

  def show
    @key = params[:id]
    @bucket_name = params[:bucket_id]
    
    begin
      @metadata = s3_service.get_object_metadata(@bucket_name, @key)
    rescue => e
      flash[:alert] = e.message
      redirect_to bucket_files_path(@bucket_name)
    end
  end

  def create
    uploaded_file = params[:file]
    prefix = params[:prefix].to_s
    
    if uploaded_file.blank?
      flash[:alert] = 'No file selected'
      redirect_to bucket_files_path(@bucket_name, prefix: prefix)
      return
    end

    begin
      # Sanitize prefix
      prefix = sanitize_prefix(prefix)
      
      # Determine the key (path) in S3
      key = if prefix.present?
        "#{prefix}/#{uploaded_file.original_filename}"
      else
        uploaded_file.original_filename
      end

      # Save uploaded file temporarily
      temp_path = Rails.root.join('tmp', SecureRandom.hex(16))
      File.binwrite(temp_path, uploaded_file.read)

      # Upload to S3
      content_type = uploaded_file.content_type.presence || 'application/octet-stream'
      s3_service.upload_file(@bucket_name, key, temp_path.to_s, content_type)

      # Clean up temp file
      File.delete(temp_path) if File.exist?(temp_path)

      redirect_to bucket_files_path(@bucket_name, prefix: prefix), notice: 'File uploaded successfully'
    rescue => e
      File.delete(temp_path) if defined?(temp_path) && File.exist?(temp_path)
      flash[:alert] = e.message
      redirect_to bucket_files_path(@bucket_name, prefix: prefix)
    end
  end

  def destroy
    key = params[:id]
    prefix = params[:prefix].to_s
    
    begin
      s3_service.delete_object(@bucket_name, key)
      redirect_to bucket_files_path(@bucket_name, prefix: prefix), notice: 'File deleted successfully'
    rescue => e
      flash[:alert] = e.message
      redirect_to bucket_files_path(@bucket_name, prefix: prefix)
    end
  end

  def download
    key = params[:id]
    
    begin
      file_content = s3_service.download_file(@bucket_name, key)
      metadata = s3_service.get_object_metadata(@bucket_name, key)
      
      filename = File.basename(key)
      
      send_data file_content,
        filename: filename,
        type: metadata[:content_type] || 'application/octet-stream',
        disposition: 'attachment'
    rescue => e
      flash[:alert] = e.message
      redirect_to bucket_files_path(@bucket_name)
    end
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

  def set_bucket
    @bucket_name = params[:bucket_id] || session[:current_bucket_name]
    
    unless @bucket_name
      redirect_to buckets_path, alert: 'Please select a bucket first'
    end
  end

  def s3_service
    @s3_service ||= S3Service.new(
      session[:aws_access_key_id],
      session[:aws_secret_access_key],
      session[:aws_region] || 'us-east-1'
    )
  end

  def sanitize_prefix(prefix)
    # Remove path traversal attempts and normalize
    prefix = prefix.gsub(/\.\./, '').gsub(/\/+/, '/').chomp('/')
    prefix = '' if prefix == '/'
    prefix
  end
end

