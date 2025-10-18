use ProfolioProject;

Select *
From dbo.Covid_Deaths
Where continent is not null 
order by 3,4

-- Select Data that we are going to be starting with

select  Location, date, total_cases, new_cases, total_deaths, population
from dbo.Covid_Deaths
where continent is not null
order by 1,2;

-- Total Cases vs Total Deaths
-- Shows likelihood of dying if you contract covid in your country

Select Location, date, total_cases,total_deaths,( total_deaths/total_cases)*100 as DeathPercentage
from dbo.Covid_Deaths
where location like 'Moro%'
order by 1,2 

-- the death percentage was increasing until 2020-09-10 then it started decreasing again

-- Total Cases vs Population
-- Shows what percentage of population infected with Covid


Select Location, date, Population, total_cases,  (total_cases/population)*100 as PercentPopulationInfected
From  dbo.Covid_Deaths
Where location like 'Moro%'
order by 1,2

-- population infected is increasing till 10 % in 2021-04- 30 wich can be considred very high 

-- Countries with Highest Infection Rate compared to Population

Select Location, Population, max(total_cases) as HighestInfectionCount,  Max((total_cases/population))*100 as PercentPopulationInfected
From  dbo.Covid_Deaths
Group by Location, Population
order by PercentPopulationInfected desc


-- Countries with Highest Death Count per Population

Select Location, MAX(Total_deaths) as TotalDeathCount
From  dbo.Covid_Deaths
--Where continent is not  null 
Group by Location
order by TotalDeathCount desc

-- BREAKING THINGS DOWN BY CONTINENT

-- Showing contintents with the highest death count per population

-- id we focus in our database we'ill see that when continent is null location 
-- is containing continenet  so we'ill try to get informtion for both cases 

Select continent, MAX(cast(Total_deaths as int)) as TotalDeathCount
 From  dbo.Covid_Deaths
Where continent is not null 
Group by continent
order by TotalDeathCount desc


Select location, MAX(cast(Total_deaths as int)) as TotalDeathCount
 From  dbo.Covid_Deaths
Where continent  is null 
Group by location
order by TotalDeathCount desc


-- GLOBAL NUMBERS

SELECT 
    location,
    SUM(TRY_CAST(new_cases AS float)) AS total_cases,
    SUM(TRY_CAST(new_deaths AS float)) AS total_deaths,
    (SUM(TRY_CAST(new_deaths AS float)) / NULLIF(SUM(TRY_CAST(new_cases AS float)), 0)) * 100 AS DeathPercentage
FROM dbo.Covid_Deaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY 1,2;


Select location, MAX(cast(Total_deaths as int)) as TotalDeathCount
 From  dbo.Covid_Deaths
Where continent  is null 
Group by location
order by TotalDeathCount desc
select *
From dbo.Covid_Vaccinations 

--Total population vs  Vaccination  
-- Shows Percentage of Population that has recieved at least one Covid Vaccine

select dea.continent, dea.location, dea.date, dea.Population, vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations)) over (partition by dea.location)
as RollingPeopleVaccinated
from dbo.Covid_Deaths dea 
join dbo.Covid_Vaccinations  vac 
on dea.location= vac.location
and dea.date= vac.date
 where dea.continent is not null 
 order by 2,3


 -- Using CTE to perform Calculation on Partition By in previous query

 with PopvsVac(Continent, location, date, Population, New_Vaccinations, RollingPeopleVaccinated )
 as 
 (
 select dea.continent, dea.location, dea.date,dea.Population, vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations)) over (partition by dea.location)
as RollingPeopleVaccinated
from dbo.Covid_Deaths dea 
join dbo.Covid_Vaccinations  vac 
on dea.location= vac.location
and dea.date= vac.date
 where dea.continent is not null 
 --order by 2,3
 
 )
 select *, (RollingPeopleVaccinated/Population)*100 as PercentageOfPeaopleVaccinated
 From PopvsVac

Drop table if exists  #PercentPopulationVaccinated


create table #PercentPopulationVaccinated(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
 )

Insert into  #PercentPopulationVaccinated
 select dea.continent, dea.location, dea.date,dea.Population, vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations)) over (partition by dea.location)
as RollingPeopleVaccinated
from dbo.Covid_Deaths dea 
join dbo.Covid_Vaccinations  vac 
on dea.location= vac.location
and dea.date= vac.date
 where dea.continent is not null 
 --order by 2,3

 Select *, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated

-- Creating View to store some visualizations

Create View PercentPopulationVaccinated as

 select dea.continent, dea.location, dea.date,dea.Population, vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations)) over (partition by dea.location)
as RollingPeopleVaccinated
from dbo.Covid_Deaths dea 
join dbo.Covid_Vaccinations  vac 
on dea.location= vac.location
and dea.date= vac.date
 where dea.continent is not null 
 --order by 2,3


 