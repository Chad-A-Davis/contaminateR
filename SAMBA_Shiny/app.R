library(shiny)
library(bslib)
library(ggplot2)
source('R/generate_data.R')
source('R/fit_models.R')
source('R/sim_grid.R', local = TRUE)

methods <- c('naive','approxdist','nonlogistic','obsloglik')
labels <- c('Naive logistic regression','Approximate distribution','Nonlogistic','Observed likelihood')
figure_slot <- function(file, heading, description) {
  tags$section(class='report-section', h2(heading),
    if (file.exists(file.path('www/figures', file)))
      tags$img(src=paste0('figures/',file), class='result-figure', alt=heading)
    else div(class='figure-placeholder', p('Figure to be added'), tags$code(file)),
    p(class='interpretation',description))
}
ui <- navbarPage(
  title='SAMBA | Simulation study',
  theme=bs_theme(version=5, bootswatch='flatly', primary='#176B70'),
  fluid=TRUE,
  header=tagList(withMathJax(), tags$head(tags$style(HTML('
    body {overflow-y:auto; font-size:16px; line-height:1.65;}
    .report {max-width:1000px; margin:0 auto; padding:35px 20px 70px;}
    .simulation {max-width:1450px; margin:0 auto; padding:30px 20px 70px;}
    h1 {font-size:clamp(30px,4vw,46px); line-height:1.18; margin-bottom:20px;}
    h2 {font-size:27px; margin:0 0 15px;} h3 {font-size:21px; margin:20px 0 10px;}
    .report-section {margin:36px 0; padding:0;}
    .eyebrow {letter-spacing:2px;color:#176B70;font-weight:700;font-size:12px;}
    .lead {font-size:19px;color:#52616b;}
    .note,.interpretation {color:#52616b;font-size:15px;}
    .figure-placeholder {min-height:280px;border:1px dashed #b9c7cd;background:#f8fafb;display:flex;flex-direction:column;align-items:center;justify-content:center;margin:15px 0;}
    .result-figure {display:block;width:100%;height:auto;margin:20px auto;}
    .table-scroll {overflow-x:auto;width:100%;} .table {width:100%;}
    .sim-settings {padding-right:25px;} .run-summary {margin:20px 0;color:#176B70;}
    .shiny-plot-output {margin:15px 0;} dt {margin-top:12px;} dd {margin-bottom:12px;}
    @media(max-width:767px){.sim-settings {padding-right:12px;margin-bottom:30px;}}
  ')))),
  tabPanel('Overview', div(class='report',
    div(class='eyebrow','RESEARCH COMPANION'),
    h1('Estimating disease associations under outcome misclassification'),
    p(class='lead','How do correction methods perform when true disease status is imperfectly observed?'),
    tags$section(class='report-section',h2('Research question'),p('Under perfect specificity and no selection bias, how do sample size, disease prevalence, false-negative rate, disease association strength and covariate effects on sensitivity affect estimation and inference for the true disease-model slope?')),
    tags$section(class='report-section',h2('Data-generating mechanism'),
      h3('Disease mechanism'),p('Independent standard normal covariates X and Z.'),
      p('$$D_i \\mid Z_i \\sim \\mathrm{Bernoulli}(p_i),\\quad \\mathrm{logit}(p_i)=\\theta_0+\\theta_Z Z_i$$'),p('The target is the log odds ratio for a one-unit increase in Z.'),
      h3('Observation mechanism'),p('$$\\mathrm{logit}(c_i)=\\beta_0+\\beta_X X_i$$'),p('$$D_i^* \\mid D_i,X_i \\sim \\mathrm{Bernoulli}(D_i c_i)$$'),p('Perfect specificity: false negatives are possible, false positives are not.')),
    tags$section(class='report-section',h2('Methods compared'),tags$dl(
      tags$dt('Naive logistic regression'),tags$dd('Uncorrected regression of observed disease status on Z.'),
      tags$dt('approxdist()'),tags$dd('SAMBA correction supplied with theoretical marginal sensitivity.'),
      tags$dt('nonlogistic()'),tags$dd('SAMBA correction supplied with true individual sensitivity.'),
      tags$dt('obsloglik()'),tags$dd('SAMBA observed likelihood with sensitivity intercept fixed at its true value.')),
      p(class='note','These comparisons use oracle information about sensitivity.')),
    tags$section(class='report-section',h2('Simulation design'),p('The full study comprises 243 conditions, 200 replications per condition, and four estimators.'),div(class='table-scroll',tableOutput('design')),p('Intercepts are calibrated to achieve the target marginal prevalence and sensitivity.'),
      h3('Evaluation criteria'),p('Relative bias, root mean squared error (RMSE), and 95% Wald interval coverage.'),tags$a(href='simulation_design.pdf',target='_blank','Read the full simulation design (PDF)')))),
  tabPanel('Interactive simulation',div(class='simulation',h1('Explore one simulation condition'),
    fluidRow(column(3,class='sim-settings',h3('Simulation settings'),
      selectInput('n','Sample size (n)',n_levels,selected=1000),
      sliderInput('pm','False-negative rate',.15,.60,.30,step=.05),
      sliderInput('pr','Disease prevalence',.05,.30,.10,step=.05),
      sliderInput('theta','Disease-model slope',.1,1,.5,step=.1),
      sliderInput('beta','Sensitivity-model slope',.1,1,.5,step=.1),
      numericInput('reps','Replications',10,min=1,max=50,step=1),
      numericInput('seed','Random seed',777,min=1,max=1000000,step=1),
      actionButton('go','Run simulation',class='btn-primary'),p(class='note','Up to 50 replications. Small runs are illustrative.')),
    column(9,p('Choose settings, then run the simulation. Results update only when you click Run.'),uiOutput('run_info'),
      tags$section(class='report-section',h2('First replication: disease classification'),div(class='table-scroll',tableOutput('classification'))),
      tags$section(class='report-section',h2('First replication: estimates and 95% intervals'),plotOutput('intervals',height='380px')),
      tags$section(class='report-section',h2('Monte Carlo performance'),div(class='table-scroll',tableOutput('performance')),p(class='note','Metrics use valid fits only and require at least two valid replications per method. Failed and invalid fits are counted separately.')),
      tags$section(class='report-section',h2('Sampling distributions'),plotOutput('distribution',height='420px')),
      tags$section(class='report-section',h2('Inspect generated data'),div(class='table-scroll',tableOutput('preview')),downloadButton('data_download','Download first dataset'),downloadButton('fit_download','Download all fits')),
      tags$section(class='report-section',h2('Fit diagnostics'),div(class='table-scroll',tableOutput('diagnostics'))))))),
  tabPanel('Study results',div(class='report',h1('Full simulation results'),p(class='lead','Results of the 243-condition, 200-replication study. Figures and interpretations will be added when available.'),
    figure_slot('relative_bias.png','Relative bias','[Add interpretation of systematic estimation error across conditions.]'),
    figure_slot('rmse.png','Root mean squared error','[Add interpretation of estimation accuracy.]'),
    figure_slot('coverage.png','95% interval coverage','[Add interpretation relative to nominal 95% coverage.]'),
    figure_slot('fit_failures.png','Fit failures and invalid estimates','[Add interpretation of numerical reliability.]'),
    tags$section(class='report-section',h2('Summary and implications'),p('[Add key findings, limitations and recommendations.]')))),
)





server <- function(input, output, session) {
  output$design <- renderTable(data.frame(Factor=c('Sample size','False-negative rate','Prevalence','Disease slope','Sensitivity slope'),Levels=c('500, 1000, 5000','0.15, 0.30, 0.60','0.05, 0.10, 0.30','0.1, 0.5, 1','0.1, 0.5, 1')))
  result <- eventReactive(input$go, {
    validate(need(requireNamespace('SAMBA',quietly=TRUE),'Install the SAMBA package to run the simulation.'),need(is.finite(input$reps) && input$reps %in% 1:50,'Enter 1–50 whole replications.'),need(is.finite(input$seed) && input$seed %in% 1:1000000,'Enter a valid whole-number seed.'))
    s <- list(n=as.integer(input$n),pm=input$pm,pr=input$pr,theta=input$theta,beta=input$beta,reps=input$reps,seed=input$seed)
    t0 <- calibrate_intercept(s$pr,s$theta); b0 <- calibrate_intercept(1-s$pm,s$beta)
    first <- NULL
    fits <- withProgress(message='Generating data and fitting models',value=0,{
      rows <- lapply(seq_len(s$reps),function(i){
        set.seed(s$seed+i-1L)
        d <- generate_data(s$n,s$pm,s$pr,s$theta,s$beta,t0,b0)
        if(i==1L) first <<- d
        f <- fit_models(d,b0,1-s$pm); f$replication <- i; f$seed <- s$seed+i-1L
        incProgress(1/s$reps,detail=paste('Replication',i,'of',s$reps)); f
      }); do.call(rbind,rows)
    })
    fits$method <- factor(fits$method,levels=methods)
    list(settings=s,first=first,fits=fits,t0=t0,b0=b0)
  })
  output$run_info <- renderUI({r<-result(); s<-r$settings; div(class='run-summary',p(sprintf('Completed: n = %d | miss rate = %.2f | prevalence = %.2f | disease slope = %.2f | sensitivity slope = %.2f | R = %d | seed = %d',s$n,s$pm,s$pr,s$theta,s$beta,s$reps,s$seed)),p(sprintf('Calibrated intercepts: theta0 = %.3f; beta0 = %.3f',r$t0,r$b0)))})
  output$classification <- renderTable({d<-result()$first; data.frame(True=c('Absent','Present'),Observed_absent=c(sum(d$D==0 & d$Dstar==0),sum(d$D==1 & d$Dstar==0)),Observed_present=c(sum(d$D==0 & d$Dstar==1),sum(d$D==1 & d$Dstar==1)))})
  output$intervals <- renderPlot({r<-result(); f<-subset(r$fits,replication==1 & status=='ok'); validate(need(nrow(f)>0,'No valid first-replication fits.')); ggplot(f,aes(estimate,method))+geom_vline(xintercept=r$settings$theta,linetype=2,color='#176B70')+geom_segment(aes(x=estimate-1.96*se,xend=estimate+1.96*se,yend=method),linewidth=.7)+geom_point(size=3)+labs(x='Estimated disease slope',y=NULL)+theme_minimal(base_size=13)})
  output$performance <- renderTable({r<-result(); t<-r$settings$theta; do.call(rbind,lapply(methods,function(m){a<-subset(r$fits,method==m); f<-subset(a,status=='ok'); k<-nrow(f); use<-r$settings$reps>1 && k>1; data.frame(Method=m,Valid=k,Failed=nrow(a)-k,Relative_bias_pct=if(use)100*mean(f$estimate-t)/t else NA_real_,RMSE=if(use)sqrt(mean((f$estimate-t)^2)) else NA_real_,Coverage_pct=if(use)100*mean(abs(f$estimate-t)<=1.96*f$se) else NA_real_)}))},digits=3)
  output$distribution <- renderPlot({r<-result(); f<-subset(r$fits,status=='ok'); validate(need(r$settings$reps>1 && nrow(f)>0,'Run multiple replications to explore sampling distributions.')); ggplot(f,aes(method,estimate))+geom_hline(yintercept=r$settings$theta,linetype=2,color='#176B70')+geom_boxplot(outlier.shape=NA)+geom_jitter(width=.12,alpha=.45)+labs(x=NULL,y='Estimated disease slope')+theme_minimal(base_size=13)})
  output$preview <- renderTable(head(result()$first,10),digits=3)
  output$diagnostics <- renderTable({f<-result()$fits; d<-f[f$status!='ok' | (!is.na(f$message)&nzchar(f$message)),c('replication','method','status','message')]; if(!nrow(d)) data.frame(Message='No diagnostics recorded by the supplied fitting function.') else head(d,50)})
  output$data_download <- downloadHandler(filename=function() 'generated_data.csv',content=function(file) write.csv(result()$first,file,row.names=FALSE))
  output$fit_download <- downloadHandler(filename=function() 'model_fits.csv',content=function(file){r<-result(); f<-r$fits; for(nm in names(r$settings)) if(nm!='seed') f[[nm]]<-r$settings[[nm]]; write.csv(f,file,row.names=FALSE)})
}
shinyApp(ui,server)
