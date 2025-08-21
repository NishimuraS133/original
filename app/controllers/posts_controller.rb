def post_params
      params.require(:post).permit(:body,:lat,:lng)
end