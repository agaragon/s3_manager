module S3Helper
  def format_file_size(bytes)
    return '0 B' if bytes.nil? || bytes == 0

    units = ['B', 'KB', 'MB', 'GB', 'TB']
    size = bytes.to_f
    unit_index = 0

    while size >= 1024 && unit_index < units.length - 1
      size /= 1024
      unit_index += 1
    end

    "#{size.round(2)} #{units[unit_index]}"
  end

  def format_date(date)
    return '' if date.nil?
    
    date.strftime('%Y-%m-%d %H:%M:%S')
  end

  def file_icon(file_type)
    case file_type&.downcase
    when 'folder'
      '📁'
    when /image/
      '🖼️'
    when /video/
      '🎥'
    when /audio/
      '🎵'
    when /pdf/
      '📄'
    when /zip|tar|gz|rar/
      '📦'
    when /text|plain/
      '📝'
    when /code|ruby|python|js|html|css/
      '💻'
    else
      '📎'
    end
  end

  def breadcrumbs(prefix)
    return [] if prefix.blank?

    parts = prefix.split('/').reject(&:blank?)
    crumbs = [{ name: 'Root', path: '' }]

    current_path = ''
    parts.each_with_index do |part, index|
      current_path += "#{part}/"
      crumbs << {
        name: part,
        path: current_path.chomp('/'),
        last: index == parts.length - 1
      }
    end

    crumbs
  end

  def file_type_from_key(key)
    ext = File.extname(key).downcase
    case ext
    when '.jpg', '.jpeg', '.png', '.gif', '.svg', '.webp'
      'image'
    when '.mp4', '.avi', '.mov', '.mkv'
      'video'
    when '.mp3', '.wav', '.ogg', '.flac'
      'audio'
    when '.pdf'
      'pdf'
    when '.zip', '.tar', '.gz', '.rar', '.7z'
      'archive'
    when '.txt', '.md'
      'text'
    when '.rb', '.py', '.js', '.ts', '.html', '.css', '.json', '.xml'
      'code'
    else
      'file'
    end
  end
end

